// Turns on sign-in codes from an authenticator app (TOTP) for the project,
// so admins can set up two-step verification at /admin/mfa.
//
// Run once, after upgrading Authentication to "Firebase Authentication with
// Identity Platform" (Firebase console → Authentication → Settings):
//
//   gcloud auth application-default login     (one time, as in make_owner.mjs)
//   npm install
//   node enable_totp.mjs [--project onepress-1e688]

import { applicationDefault, initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';

const args = process.argv.slice(2);
const i = args.indexOf('--project');
const projectId = i >= 0 ? args[i + 1] : 'onepress-1e688';

initializeApp({ credential: applicationDefault(), projectId });
await getAuth().projectConfigManager().updateProjectConfig({
  multiFactorConfig: {
    providerConfigs: [
      // Codes from the step before and after are also accepted (clock drift).
      { state: 'ENABLED', totpProviderConfig: { adjacentIntervals: 1 } },
    ],
  },
});
console.log(`Authenticator-app codes are on for ${projectId}.`);
