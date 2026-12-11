import { FieldValue } from "firebase-admin/firestore";
import { HttpsError, onCall } from "firebase-functions/v2/https";

import { audit, auth, db, isRole, requestCountry, requireRole } from "./common.js";

/**
 * The admin team (owners only): invite by email, change a role, remove.
 * A role is a custom claim on the account plus a mirror in `admins/{uid}`
 * for listing. Tokens are revoked on every change so it takes effect at
 * once, not after the hour-long token expires.
 */

async function setRoleClaim(uid: string, role: string | null) {
  const user = await auth().getUser(uid);
  const claims = { ...(user.customClaims ?? {}) };
  if (role) claims.role = role;
  else delete claims.role;
  await auth().setCustomUserClaims(uid, claims);
  await auth().revokeRefreshTokens(uid);
}

async function ownerCount(): Promise<number> {
  const snap = await db().collection("admins").where("role", "==", "owner").count().get();
  return snap.data().count;
}

export const adminInvite = onCall({ region: "europe-west1" }, async (request) => {
  const me = requireRole(request, ["owner"]);
  const email = String(request.data?.email ?? "").trim().toLowerCase();
  const role = request.data?.role;
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(email)) {
    throw new HttpsError("invalid-argument", "Enter a valid email.");
  }
  if (!isRole(role)) throw new HttpsError("invalid-argument", "Unknown role.");

  let user;
  let created = false;
  try {
    user = await auth().getUserByEmail(email);
  } catch {
    // No account yet: create one without a password. They set their own
    // with the link below; nobody else ever knows it.
    user = await auth().createUser({ email, emailVerified: false });
    created = true;
  }
  await setRoleClaim(user.uid, role);
  await db().collection("admins").doc(user.uid).set(
    {
      email,
      name: user.displayName ?? "",
      role,
      invitedBy: me.uid,
      invitedAt: FieldValue.serverTimestamp(),
    },
    { merge: true },
  );
  // A link to choose a password. Firebase doesn't send it from here: the
  // owner passes it on (or the new admin uses "Forgot password").
  const link = await auth().generatePasswordResetLink(email);
  await audit({
    by: me.uid,
    action: "team.invite",
    target: `admins/${user.uid}`,
    after: { email, role },
    country: requestCountry(request.rawRequest),
  });
  return { uid: user.uid, created, link };
});

export const adminSetRole = onCall({ region: "europe-west1" }, async (request) => {
  const me = requireRole(request, ["owner"]);
  const uid = String(request.data?.uid ?? "");
  const role = request.data?.role;
  if (!uid || !isRole(role)) throw new HttpsError("invalid-argument", "uid and role needed.");
  const ref = db().collection("admins").doc(uid);
  const before = (await ref.get()).data();
  if (!before) throw new HttpsError("not-found", "Not an admin.");
  if (before.role === "owner" && role !== "owner" && (await ownerCount()) <= 1) {
    throw new HttpsError("failed-precondition", "Keep at least one owner.");
  }
  await setRoleClaim(uid, role);
  await ref.set({ role, updatedAt: FieldValue.serverTimestamp() }, { merge: true });
  await audit({
    by: me.uid,
    action: "team.role",
    target: `admins/${uid}`,
    before: { role: before.role },
    after: { role },
    country: requestCountry(request.rawRequest),
  });
  return { ok: true };
});

export const adminRemove = onCall({ region: "europe-west1" }, async (request) => {
  const me = requireRole(request, ["owner"]);
  const uid = String(request.data?.uid ?? "");
  if (!uid) throw new HttpsError("invalid-argument", "uid needed.");
  if (uid === me.uid) throw new HttpsError("failed-precondition", "You can't remove yourself.");
  const ref = db().collection("admins").doc(uid);
  const before = (await ref.get()).data();
  if (before?.role === "owner" && (await ownerCount()) <= 1) {
    throw new HttpsError("failed-precondition", "Keep at least one owner.");
  }
  await setRoleClaim(uid, null);
  await ref.delete();
  await audit({
    by: me.uid,
    action: "team.remove",
    target: `admins/${uid}`,
    before: before ?? null,
    country: requestCountry(request.rawRequest),
  });
  return { ok: true };
});
