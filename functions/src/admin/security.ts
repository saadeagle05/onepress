import { FieldValue, Timestamp } from "firebase-admin/firestore";
import { HttpsError, onCall } from "firebase-functions/v2/https";

import {
  audit,
  auth,
  db,
  emailKey,
  isRole,
  maskEmail,
  requestCountry,
  requireRole,
  ANY_ADMIN,
} from "./common.js";

/** Failures counted within this window… */
const WINDOW_MS = 15 * 60 * 1000;
/** …lock the account at this many… */
const MAX_FAILURES = 5;
/** …for this long. */
const LOCK_MS = 15 * 60 * 1000;

/**
 * Before an admin signs in: is this email locked? Callable without an
 * account (it's asked before sign-in). Says nothing about whether the
 * email exists.
 */
export const adminLoginCheck = onCall({ region: "europe-west1" }, async (request) => {
  const email = String(request.data?.email ?? "");
  if (!email) return { lockedUntil: null };
  const lock = await db().collection("adminLocks").doc(emailKey(email)).get();
  const until = lock.get("lockedUntil") as Timestamp | undefined;
  return { lockedUntil: until && until.toMillis() > Date.now() ? until.toMillis() : null };
});

/**
 * Records a failed sign-in (admin panel or shop). Five failures in 15
 * minutes lock the account for 15 minutes: the `lockedUntil` claim makes
 * the security rules refuse it everywhere, and its sessions are revoked.
 */
export const adminLoginFailed = onCall({ region: "europe-west1" }, async (request) => {
  const email = String(request.data?.email ?? "").trim().toLowerCase().slice(0, 320);
  const kind = request.data?.kind === "shop" ? "shop" : "admin";
  if (!email.includes("@")) return { ok: true };
  const key = emailKey(email);
  const country = requestCountry(request.rawRequest);
  const now = Date.now();

  await db().collection("loginFailures").add({
    email: maskEmail(email),
    emailKey: key,
    kind,
    reason: String(request.data?.reason ?? "").slice(0, 60),
    country,
    at: FieldValue.serverTimestamp(),
  });

  const lockRef = db().collection("adminLocks").doc(key);
  const lockedUntil = await db().runTransaction(async (tx) => {
    const snap = await tx.get(lockRef);
    const recent = ((snap.get("failures") as number[] | undefined) ?? []).filter(
      (t) => now - t < WINDOW_MS,
    );
    recent.push(now);
    const lock = recent.length >= MAX_FAILURES ? now + LOCK_MS : null;
    tx.set(lockRef, {
      failures: recent.slice(-MAX_FAILURES * 2),
      lockedUntil: lock ? Timestamp.fromMillis(lock) : snap.get("lockedUntil") ?? null,
      updatedAt: FieldValue.serverTimestamp(),
    });
    return lock;
  });

  if (lockedUntil) {
    try {
      const user = await auth().getUserByEmail(email);
      if (isRole(user.customClaims?.role)) {
        await auth().setCustomUserClaims(user.uid, {
          ...(user.customClaims ?? {}),
          lockedUntil,
        });
        await auth().revokeRefreshTokens(user.uid);
        await audit({
          by: "system",
          action: "security.lock",
          target: `admins/${user.uid}`,
          after: { lockedUntil: new Date(lockedUntil).toISOString() },
          country,
        });
      }
    } catch {
      // No such account: nothing to lock beyond the record above.
    }
  }
  return { ok: true };
});

/**
 * After an admin signs in: records it in the login history with the
 * device and country, and clears old failures.
 */
export const adminSessionStart = onCall({ region: "europe-west1" }, async (request) => {
  const me = requireRole(request, ANY_ADMIN);
  const device = ["phone", "tablet", "computer"].includes(request.data?.device)
    ? request.data.device
    : "computer";
  const country = requestCountry(request.rawRequest);
  const ua = String(request.rawRequest?.headers?.["user-agent"] ?? "").slice(0, 200);
  await db().collection("loginHistory").add({
    uid: me.uid,
    email: me.email,
    kind: "admin",
    role: me.role,
    device,
    country,
    userAgent: ua,
    createdAt: FieldValue.serverTimestamp(),
  });
  await db().collection("admins").doc(me.uid).set(
    {
      email: me.email,
      role: me.role,
      lastLogin: FieldValue.serverTimestamp(),
      lastCountry: country,
    },
    { merge: true },
  );
  if (me.email) await db().collection("adminLocks").doc(emailKey(me.email)).delete();
  // An expired lock claim is harmless, but tidy it away.
  const user = await auth().getUser(me.uid);
  const claims = user.customClaims ?? {};
  if (typeof claims.lockedUntil === "number" && claims.lockedUntil < Date.now()) {
    delete claims.lockedUntil;
    await auth().setCustomUserClaims(me.uid, claims);
  }
  return { ok: true, country };
});

/** Unlocks an account before its 15 minutes are up (owners). */
export const adminUnlock = onCall({ region: "europe-west1" }, async (request) => {
  const me = requireRole(request, ["owner"]);
  const email = String(request.data?.email ?? "").trim().toLowerCase();
  if (!email) throw new HttpsError("invalid-argument", "email needed.");
  await db().collection("adminLocks").doc(emailKey(email)).delete();
  try {
    const user = await auth().getUserByEmail(email);
    const claims = { ...(user.customClaims ?? {}) };
    delete claims.lockedUntil;
    await auth().setCustomUserClaims(user.uid, claims);
  } catch {
    // No account.
  }
  await audit({ by: me.uid, action: "security.unlock", target: email });
  return { ok: true };
});
