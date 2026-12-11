// Makes one existing account the first OnePress admin owner.
//
// Run it once, yourself, from this folder:
//
//   1. Create your account first: open the shop, Log in → Sign up (or
//      "Continue with Google"). You choose your own password there; this
//      script never sees or sets a password.
//   2. Let this computer act as you on Google Cloud (one time):
//        gcloud auth application-default login
//      (or set GOOGLE_APPLICATION_CREDENTIALS to a service-account key file
//      that you keep outside the project and never commit).
//   3. npm install
//      node make_owner.mjs you@example.com
//
// It sets the `role: "owner"` claim, adds you to `admins`, and gives you
// 7 days to set up two-step verification (owners must use it after that).
// Sign out and in again at /admin afterwards so your new role shows.
//
// Options:  --project <id>   (default onepress-1e688)
//           --grace-days <n> (default 7, 0 = MFA required at once)

import { applicationDefault, initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { FieldValue, getFirestore } from 'firebase-admin/firestore';

const args = process.argv.slice(2);
const flag = (name, fallback) => {
  const i = args.indexOf(name);
  return i >= 0 ? args[i + 1] : fallback;
};
const email = args.find((a) => a.includes('@'))?.trim().toLowerCase();
const projectId = flag('--project', 'onepress-1e688');
const graceDays = Number(flag('--grace-days', '7'));

if (!email) {
  console.error('Usage: node make_owner.mjs you@example.com [--project id] [--grace-days 7]');
  process.exit(1);
}

initializeApp({ credential: applicationDefault(), projectId });
const auth = getAuth();
const db = getFirestore();

let user;
try {
  user = await auth.getUserByEmail(email);
} catch {
  console.error(`No account for ${email} in ${projectId}. Sign up in the shop first, then run this again.`);
  process.exit(1);
}

const owners = await db.collection('admins').where('role', '==', 'owner').count().get();
if (owners.data().count > 0 && !args.includes('--force')) {
  console.error('There is already an owner. Add more admins from the Admin team page, or pass --force.');
  process.exit(1);
}

const claims = { ...(user.customClaims ?? {}), role: 'owner' };
delete claims.lockedUntil;
if (graceDays > 0) claims.mfaGraceUntil = Date.now() + graceDays * 86400000;
else delete claims.mfaGraceUntil;

await auth.setCustomUserClaims(user.uid, claims);
await auth.revokeRefreshTokens(user.uid);
await db.collection('admins').doc(user.uid).set(
  { email, name: user.displayName ?? '', role: 'owner', invitedBy: 'make_owner.mjs', invitedAt: FieldValue.serverTimestamp() },
  { merge: true },
);
await db.collection('audit').add({
  by: 'system', byEmail: 'make_owner.mjs', action: 'team.bootstrapOwner',
  target: `admins/${user.uid}`, before: null, after: { email, role: 'owner' }, country: '',
  at: FieldValue.serverTimestamp(),
});

console.log(`✔ ${email} is now an owner of ${projectId}.`);
if (graceDays > 0) {
  console.log(`  Set up two-step verification within ${graceDays} days (you'll be asked at /admin).`);
}
console.log('  Sign out and in again at /admin.');
