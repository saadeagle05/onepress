import { FieldValue, getFirestore } from "firebase-admin/firestore";
import * as logger from "firebase-functions/logger";
import { HttpsError, onCall } from "firebase-functions/v2/https";

import { STORES, type StoreKey } from "../pricing.js";
import {
  allSecrets,
  amazonCredentialId,
  amazonCredentialSecret,
  amazonPartnerTag,
  aliexpressKeys,
  sheinApiKey,
  trendyolApiKey,
} from "../sources/secrets.js";
import { AliExpressSource } from "../sources/aliexpress.js";
import { AmazonSource } from "../sources/amazon.js";
import { SheinSource } from "../sources/shein.js";
import type { PriceSource } from "../sources/source.js";
import { TrendyolSource } from "../sources/trendyol.js";
import { updateAllPrices } from "../updatePrices.js";
import { audit, MANAGERS, requestCountry, requireRole } from "./common.js";

/** The store sources, built from the secrets (only inside a function). */
export function buildSources(only?: StoreKey): PriceSource[] {
  const all: PriceSource[] = [
    new AmazonSource({
      credentialId: amazonCredentialId.value(),
      credentialSecret: amazonCredentialSecret.value(),
      partnerTag: amazonPartnerTag.value(),
    }),
    new TrendyolSource(trendyolApiKey.value()),
    new SheinSource(sheinApiKey.value()),
    new AliExpressSource(aliexpressKeys()),
  ];
  return only ? all.filter((s) => s.store === only) : all;
}

/**
 * Runs a price update and records it: a `syncLogs` entry for the run and
 * `storeStatus/{store}` (connected, last sync, products, last error) for
 * the Stores page.
 */
export async function runSync(trigger: "schedule" | "manual", by: string, only?: StoreKey) {
  const db = getFirestore();
  const sources = buildSources(only);
  const startedAt = new Date();
  const errors: string[] = [];
  let stats;
  try {
    stats = await updateAllPrices(db, sources, {
      log: (message, data) => {
        errors.push(`${message}${data?.error ? `: ${data.error}` : ""}`.slice(0, 300));
        logger.warn(message, data);
      },
    });
  } catch (e) {
    errors.push(String(e).slice(0, 300));
  }
  const finishedAt = new Date();
  const ok = errors.length === 0 && (stats?.failedWrites ?? 0) === 0;
  const log = await db.collection("syncLogs").add({
    trigger,
    by,
    stores: sources.map((s) => s.store),
    startedAt,
    finishedAt,
    ms: finishedAt.getTime() - startedAt.getTime(),
    ok,
    stats: stats ?? null,
    errors: errors.slice(0, 20),
  });
  for (const s of sources) {
    const failed = stats?.failedStores.includes(s.store) || !stats;
    const count = (await db.collection("products").where("stores", "array-contains", s.store).count().get())
      .data().count;
    await db.collection("storeStatus").doc(s.store).set(
      {
        connected: s.connected ?? true,
        lastSync: finishedAt,
        lastOk: failed ? FieldValue.delete() : finishedAt,
        lastError: failed ? (errors.find((e) => e.startsWith(s.store)) ?? errors[0] ?? "failed") : "",
        lastLogId: log.id,
        products: count,
      },
      { merge: true },
    );
  }
  return { logId: log.id, ok, stats: stats ?? null, errors };
}

/** "Sync now" on the Stores page (owners, managers). */
export const adminSyncNow = onCall(
  { region: "europe-west1", secrets: allSecrets, timeoutSeconds: 540, memory: "512MiB" },
  async (request) => {
    const me = requireRole(request, MANAGERS);
    const store = request.data?.store;
    if (store !== undefined && !(STORES as readonly string[]).includes(store)) {
      throw new HttpsError("invalid-argument", "Unknown store.");
    }
    const result = await runSync("manual", me.uid, store as StoreKey | undefined);
    await audit({
      by: me.uid,
      action: "stores.syncNow",
      target: `storeStatus/${store ?? "all"}`,
      after: { ok: result.ok, logId: result.logId },
      country: requestCountry(request.rawRequest),
    });
    return result;
  },
);
