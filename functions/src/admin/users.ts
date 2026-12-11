import { FieldValue } from "firebase-admin/firestore";
import { HttpsError, onCall } from "firebase-functions/v2/https";

import { audit, auth, db, MANAGERS, requestCountry, requireRole, SUPPORT } from "./common.js";

const SUBCOLLECTIONS = ["saved", "favorites", "outfits", "savedOutfits"];

/**
 * Shoppers, for the Users page: Firebase Auth accounts merged with their
 * `users/{uid}` documents. Owners, managers and support (read-only).
 */
export const adminListUsers = onCall({ region: "europe-west1" }, async (request) => {
  requireRole(request, SUPPORT);
  const pageToken = request.data?.pageToken ? String(request.data.pageToken) : undefined;
  const page = await auth().listUsers(Math.min(Number(request.data?.limit) || 500, 1000), pageToken);
  const docs = page.users.length
    ? await db().getAll(...page.users.map((u) => db().collection("users").doc(u.uid)))
    : [];
  const newsletter = new Set(
    (await db().collection("newsletter").where("status", "==", "subscribed").select().get()).docs.map(
      (d) => d.id,
    ),
  );
  const users = page.users.map((u, i) => {
    const data = docs[i]?.data() ?? {};
    return {
      uid: u.uid,
      name: u.displayName ?? data.displayName ?? "",
      email: u.email ?? "",
      createdAt: u.metadata.creationTime ? Date.parse(u.metadata.creationTime) : null,
      lastLogin: u.metadata.lastSignInTime ? Date.parse(u.metadata.lastSignInTime) : null,
      disabled: u.disabled,
      providers: u.providerData.map((p) => p.providerId),
      country: data.country ?? "",
      language: data.language ?? data.preferences?.language ?? "",
      savedItems: Array.isArray(data.savedItems) ? data.savedItems.length : (data.savedCount ?? null),
      savedLooks: Array.isArray(data.savedLooks) ? data.savedLooks.length : (data.looksCount ?? null),
      newsletter: u.email ? newsletter.has(u.email.toLowerCase()) : false,
      admin: typeof u.customClaims?.role === "string" ? u.customClaims.role : null,
    };
  });
  return { users, nextPageToken: page.pageToken ?? null };
});

/** One shopper's details: account, profile, counts, recent sign-ins. */
export const adminGetUser = onCall({ region: "europe-west1" }, async (request) => {
  requireRole(request, SUPPORT);
  const uid = String(request.data?.uid ?? "");
  if (!uid) throw new HttpsError("invalid-argument", "uid needed.");
  const u = await auth().getUser(uid);
  const ref = db().collection("users").doc(uid);
  const [profile, logins, counts] = await Promise.all([
    ref.get(),
    db().collection("loginHistory").where("uid", "==", uid).orderBy("createdAt", "desc").limit(20).get(),
    Promise.all(SUBCOLLECTIONS.map(async (c) => [c, (await ref.collection(c).count().get()).data().count] as const)),
  ]);
  return {
    uid,
    name: u.displayName ?? "",
    email: u.email ?? "",
    emailVerified: u.emailVerified,
    disabled: u.disabled,
    createdAt: u.metadata.creationTime ? Date.parse(u.metadata.creationTime) : null,
    lastLogin: u.metadata.lastSignInTime ? Date.parse(u.metadata.lastSignInTime) : null,
    providers: u.providerData.map((p) => p.providerId),
    profile: profile.data() ?? {},
    counts: Object.fromEntries(counts),
    logins: logins.docs.map((d) => ({
      at: d.get("createdAt")?.toMillis?.() ?? null,
      device: d.get("device") ?? "",
      kind: d.get("kind") ?? "",
      method: d.get("method") ?? "",
    })),
  };
});

export const adminSetUserDisabled = onCall({ region: "europe-west1" }, async (request) => {
  const me = requireRole(request, MANAGERS);
  const uid = String(request.data?.uid ?? "");
  const disabled = request.data?.disabled === true;
  if (!uid) throw new HttpsError("invalid-argument", "uid needed.");
  const user = await auth().getUser(uid);
  if (user.customClaims?.role === "owner") {
    throw new HttpsError("failed-precondition", "Owners can't be disabled here.");
  }
  await auth().updateUser(uid, { disabled });
  if (disabled) await auth().revokeRefreshTokens(uid);
  await audit({
    by: me.uid,
    action: disabled ? "user.disable" : "user.enable",
    target: `users/${uid}`,
    before: { disabled: user.disabled },
    after: { disabled },
    country: requestCountry(request.rawRequest),
  });
  return { ok: true };
});

/** Deletes a shopper's account and everything stored for them. */
export const adminDeleteUser = onCall({ region: "europe-west1" }, async (request) => {
  const me = requireRole(request, MANAGERS);
  const uid = String(request.data?.uid ?? "");
  if (!uid) throw new HttpsError("invalid-argument", "uid needed.");
  const user = await auth().getUser(uid);
  if (user.customClaims?.role) {
    throw new HttpsError("failed-precondition", "Remove their admin role first.");
  }
  await db().recursiveDelete(db().collection("users").doc(uid));
  await db().collection("userNotes").doc(uid).delete();
  if (user.email) {
    await db().collection("newsletter").doc(user.email.toLowerCase()).delete();
  }
  await auth().deleteUser(uid);
  await audit({
    by: me.uid,
    action: "user.delete",
    target: `users/${uid}`,
    before: { email: user.email, name: user.displayName },
    country: requestCountry(request.rawRequest),
  });
  return { ok: true };
});

/**
 * Everything stored about one shopper, for a KVKK (Turkish data
 * protection) request: account, profile, saved items, looks, newsletter,
 * support messages, sign-ins and their clicks.
 */
export const adminExportUser = onCall({ region: "europe-west1" }, async (request) => {
  const me = requireRole(request, MANAGERS);
  const uid = String(request.data?.uid ?? "");
  if (!uid) throw new HttpsError("invalid-argument", "uid needed.");
  const u = await auth().getUser(uid);
  const ref = db().collection("users").doc(uid);
  const sub: Record<string, unknown[]> = {};
  for (const c of SUBCOLLECTIONS) {
    sub[c] = (await ref.collection(c).get()).docs.map((d) => ({ id: d.id, ...d.data() }));
  }
  const email = (u.email ?? "").toLowerCase();
  const [profile, logins, clicks, support, newsletter] = await Promise.all([
    ref.get(),
    db().collection("loginHistory").where("uid", "==", uid).get(),
    db().collection("clicks").where("uid", "==", uid).get(),
    email ? db().collection("supportMessages").where("email", "==", email).get() : null,
    email ? db().collection("newsletter").doc(email).get() : null,
  ]);
  await audit({
    by: me.uid,
    action: "user.export",
    target: `users/${uid}`,
    country: requestCountry(request.rawRequest),
  });
  const plain = (v: unknown) => JSON.parse(JSON.stringify(v, (_k, x) =>
    x && typeof x === "object" && typeof x.toDate === "function" ? x.toDate().toISOString() : x));
  return plain({
    exportedAt: new Date().toISOString(),
    account: {
      uid,
      email: u.email,
      name: u.displayName,
      createdAt: u.metadata.creationTime,
      lastLogin: u.metadata.lastSignInTime,
      providers: u.providerData.map((p) => p.providerId),
    },
    profile: profile.data() ?? null,
    ...sub,
    newsletter: newsletter?.data() ?? null,
    supportMessages: support?.docs.map((d) => d.data()) ?? [],
    loginHistory: logins.docs.map((d) => d.data()),
    clicks: clicks.docs.map((d) => d.data()),
  });
});

/** Adds a private team note to a shopper (owners, managers, support). */
export const adminNote = onCall({ region: "europe-west1" }, async (request) => {
  const me = requireRole(request, SUPPORT);
  const uid = String(request.data?.uid ?? "");
  const text = String(request.data?.text ?? "").slice(0, 2000);
  if (!uid || !text) throw new HttpsError("invalid-argument", "uid and text needed.");
  await db().collection("userNotes").doc(uid).set(
    {
      notes: FieldValue.arrayUnion({ text, by: me.email, at: Date.now() }),
      updatedBy: me.uid,
      updatedAt: FieldValue.serverTimestamp(),
    },
    { merge: true },
  );
  return { ok: true };
});
