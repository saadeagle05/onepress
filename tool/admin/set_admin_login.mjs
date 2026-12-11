// Gives one account (by UID) an email + password sign-in, creating the
// account with that UID if it does not exist yet. Then run make_owner.mjs.
//
//   gcloud auth application-default login      (one time)
//   node set_admin_login.mjs <uid> <email>
//
// The password is asked for on screen (hidden); it is never stored or logged.
// Options: --project <id> (default onepress-1e688)

import { applicationDefault, initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import readline from 'node:readline';

const args = process.argv.slice(2);
const flagAt = args.indexOf('--project');
const projectId = flagAt >= 0 ? args[flagAt + 1] : 'onepress-1e688';
const positional = args.filter((a, i) => !a.startsWith('--') && i !== flagAt + 1);
const [uid, rawEmail] = positional;
const email = rawEmail?.trim().toLowerCase();

if (!uid || !email?.includes('@')) {
  console.error('Usage: node set_admin_login.mjs <uid> <email> [--project id]');
  process.exit(1);
}

function askHidden(question) {
  return new Promise((resolve) => {
    const rl = readline.createInterface({ input: process.stdin, output: process.stdout, terminal: true });
    rl._writeToOutput = (s) => rl.output.write(s.startsWith(question) ? s : '');
    rl.question(question, (answer) => { rl.close(); process.stdout.write('\n'); resolve(answer); });
  });
}

const password = await askHidden('Password for the admin account: ');
if (password.length < 6) {
  console.error('Password must be at least 6 characters.');
  process.exit(1);
}

initializeApp({ credential: applicationDefault(), projectId });
const auth = getAuth();

let exists = true;
try { await auth.getUser(uid); } catch { exists = false; }

if (exists) {
  await auth.updateUser(uid, { email, password, emailVerified: true });
  console.log(`✔ Updated ${uid}: sign-in is now ${email} + your password.`);
} else {
  await auth.createUser({ uid, email, password, emailVerified: true });
  console.log(`✔ Created ${uid} with ${email} + your password.`);
}
console.log(`Next: node make_owner.mjs ${email}`);
