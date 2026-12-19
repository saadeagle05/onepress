import { getFirestore } from "firebase-admin/firestore";
import * as logger from "firebase-functions/logger";
import { HttpsError, onCall } from "firebase-functions/v2/https";
import { onSchedule } from "firebase-functions/v2/scheduler";

import { ALIEXPRESS_CATALOG, importAliExpress } from "../aliexpressImport.js";
import { AliExpressClient, hasKeys } from "../sources/aliexpressApi.js";
import { aliexpressKeys, aliexpressSecrets } from "../sources/secrets.js";
import { audit, MANAGERS, requestCountry, requireRole } from "./common.js";

/** Runs an import and records it in `syncLogs`, like a price sync. */
async function runImport(trigger: "schedule" | "manual", by: string, only?: string[]) {
  const db = getFirestore();
  const keys = aliexpressKeys();
  if (!hasKeys(keys)) {
    throw new HttpsError(
      "failed-precondition",
      "AliExpress is not connected yet: set the ALIEXPRESS_* secrets first.",
    );
  }
  const startedAt = new Date();
  const errors: string[] = [];
  const stats = await importAliExpress(db, new AliExpressClient(keys), {
    only,
    log: (message, data) => {
      errors.push(`${message}${data?.error ? `: ${data.error}` : ""}`.slice(0, 300));
      logger.warn(message, data);
    },
  });
  const finishedAt = new Date();
  const log = await db.collection("syncLogs").add({
    trigger,
    by,
    kind: "import",
    stores: ["aliexpress"],
    startedAt,
    finishedAt,
    ms: finishedAt.getTime() - startedAt.getTime(),
    ok: stats.failed.length === 0,
    stats,
    errors: errors.slice(0, 20),
  });
  return { logId: log.id, ok: stats.failed.length === 0, stats, errors };
}

/**
 * Adds new AliExpress best sellers for each East Africa delivery country
 * (Kenya, Djibouti, Somalia, Ethiopia), once a day. Does
 * nothing until the AliExpress keys are set.
 */
export const importAliexpressDaily = onSchedule(
  {
    schedule: "every day 03:00",
    timeZone: "Africa/Nairobi",
    secrets: aliexpressSecrets,
    timeoutSeconds: 540,
    memory: "512MiB",
    retryCount: 0,
  },
  async () => {
    if (!hasKeys(aliexpressKeys())) {
      logger.info("AliExpress import skipped: not connected yet");
      return;
    }
    const result = await runImport("schedule", "system");
    logger.info("AliExpress import", { ...result.stats });
  },
);

/** "Import from AliExpress" in the admin panel (owners, managers). */
export const adminImportAliexpress = onCall(
  { region: "europe-west1", secrets: aliexpressSecrets, timeoutSeconds: 540, memory: "512MiB" },
  async (request) => {
    const me = requireRole(request, MANAGERS);
    const only = request.data?.subcategories;
    if (
      only !== undefined &&
      !(Array.isArray(only) && only.every((s) => typeof s === "string" && s in ALIEXPRESS_CATALOG))
    ) {
      throw new HttpsError("invalid-argument", "Unknown subcategory.");
    }
    const result = await runImport("manual", me.uid, only as string[] | undefined);
    await audit({
      by: me.uid,
      action: "stores.importAliexpress",
      target: "products",
      after: { ok: result.ok, logId: result.logId, added: result.stats.added },
      country: requestCountry(request.rawRequest),
    });
    return result;
  },
);
