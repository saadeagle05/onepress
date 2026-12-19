import { defineSecret } from "firebase-functions/params";

/**
 * Store API keys, kept in Firebase secrets (Google Cloud Secret Manager),
 * never in the code or the repository. Set each one before deploying:
 *
 *   firebase functions:secrets:set AMAZON_CREATORS_CREDENTIAL_ID
 *
 * Every secret listed here must exist when the function is deployed, even
 * one whose store isn't connected yet (any placeholder value will do).
 */
export const amazonCredentialId = defineSecret("AMAZON_CREATORS_CREDENTIAL_ID");
export const amazonCredentialSecret = defineSecret(
  "AMAZON_CREATORS_CREDENTIAL_SECRET",
);
export const amazonPartnerTag = defineSecret("AMAZON_PARTNER_TAG");
export const trendyolApiKey = defineSecret("TRENDYOL_API_KEY");
export const sheinApiKey = defineSecret("SHEIN_API_KEY");

/** AliExpress Portals: App Key, App Secret and Tracking ID. */
export const aliexpressAppKey = defineSecret("ALIEXPRESS_APP_KEY");
export const aliexpressAppSecret = defineSecret("ALIEXPRESS_APP_SECRET");
export const aliexpressTrackingId = defineSecret("ALIEXPRESS_TRACKING_ID");

/** The AliExpress keys (only inside a function that lists the secrets). */
export const aliexpressKeys = () => ({
  appKey: aliexpressAppKey.value(),
  appSecret: aliexpressAppSecret.value(),
  trackingId: aliexpressTrackingId.value(),
});

export const aliexpressSecrets = [aliexpressAppKey, aliexpressAppSecret, aliexpressTrackingId];

export const allSecrets = [
  amazonCredentialId,
  amazonCredentialSecret,
  amazonPartnerTag,
  trendyolApiKey,
  sheinApiKey,
  ...aliexpressSecrets,
];
