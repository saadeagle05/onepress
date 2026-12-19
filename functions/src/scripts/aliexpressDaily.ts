/**
 * The East Africa shop's daily AliExpress run, outside Cloud Functions, so
 * it works on Firebase's free Spark plan: adds new best sellers for each
 * delivery country, then refreshes every AliExpress price. Writes a
 * `syncLogs` entry and `storeStatus/aliexpress` for the admin Stores page.
 *
 * Runs every night from GitHub Actions (.github/workflows/aliexpress-import.yml),
 * or by hand on this computer:
 *
 *   cd functions
 *   GOOGLE_APPLICATION_CREDENTIALS=/path/to/service-account.json \
 *     node --env-file=$HOME/Documents/aliexpress-affiliate/.env \
 *     lib/src/scripts/aliexpressDaily.js
 *
 * Needs ALIEXPRESS_APP_KEY, ALIEXPRESS_APP_SECRET and ALIEXPRESS_TRACKING_ID
 * in the environment, and a Firebase service account key (Project settings
 * → Service accounts) in GOOGLE_APPLICATION_CREDENTIALS. Neither is ever
 * printed.
 */
import { applicationDefault, initializeApp } from "firebase-admin/app";
import { FieldValue, getFirestore } from "firebase-admin/firestore";

import { importAliExpress } from "../aliexpressImport.js";
import { AliExpressSource } from "../sources/aliexpress.js";
import { AliExpressClient, hasKeys } from "../sources/aliexpressApi.js";
import { updateAllPrices } from "../updatePrices.js";

const PROJECT_ID = process.env.FIREBASE_PROJECT_ID ?? "onepress-1e688";

async function main() {
  const keys = {
    appKey: process.env.ALIEXPRESS_APP_KEY ?? "",
    appSecret: process.env.ALIEXPRESS_APP_SECRET ?? "",
    trackingId: process.env.ALIEXPRESS_TRACKING_ID ?? "",
  };
  if (!hasKeys(keys)) {
    console.error("AliExpress keys missing: set ALIEXPRESS_APP_KEY, ALIEXPRESS_APP_SECRET and ALIEXPRESS_TRACKING_ID.");
    process.exit(2);
  }
  if (!process.env.GOOGLE_APPLICATION_CREDENTIALS) {
    console.error("Firebase service account missing: set GOOGLE_APPLICATION_CREDENTIALS.");
    process.exit(2);
  }

  initializeApp({ credential: applicationDefault(), projectId: PROJECT_ID });
  const db = getFirestore();
  const errors: string[] = [];
  const log = (message: string, data?: Record<string, unknown>) => {
    const line = `${message}${data?.error ? `: ${data.error}` : ""}`.slice(0, 300);
    errors.push(line);
    console.warn(line);
  };

  const startedAt = new Date();
  const imported = await importAliExpress(db, new AliExpressClient(keys), { log });
  console.log("Import:", JSON.stringify(imported));
  const source = new AliExpressSource(keys);
  const prices = await updateAllPrices(db, [source], { log });
  console.log("Prices:", JSON.stringify(prices));
  const finishedAt = new Date();

  const ok = imported.failed.length === 0 && prices.failedStores.length === 0 && prices.failedWrites === 0;
  const entry = await db.collection("syncLogs").add({
    trigger: "schedule",
    by: "github-actions",
    kind: "import",
    stores: ["aliexpress"],
    startedAt,
    finishedAt,
    ms: finishedAt.getTime() - startedAt.getTime(),
    ok,
    stats: { import: imported, prices },
    errors: errors.slice(0, 20),
  });
  const products = (
    await db.collection("products").where("stores", "array-contains", "aliexpress").count().get()
  ).data().count;
  await db.collection("storeStatus").doc("aliexpress").set(
    {
      connected: true,
      lastSync: finishedAt,
      lastOk: ok ? finishedAt : FieldValue.delete(),
      lastError: ok ? "" : (errors[0] ?? "failed"),
      lastLogId: entry.id,
      products,
    },
    { merge: true },
  );
  console.log(`Done: ${products} AliExpress products in the shop.`);
  if (!ok) process.exitCode = 1;
}

main().catch((e) => {
  console.error(String(e).slice(0, 500));
  process.exit(1);
});
