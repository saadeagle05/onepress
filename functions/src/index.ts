import { initializeApp } from "firebase-admin/app";
import * as logger from "firebase-functions/logger";
import { setGlobalOptions } from "firebase-functions/v2";
import { onSchedule } from "firebase-functions/v2/scheduler";

import { runSync } from "./admin/sync.js";
import { allSecrets } from "./sources/secrets.js";

initializeApp();
setGlobalOptions({ region: "europe-west1", maxInstances: 2 });

/**
 * Updates every product's prices from the stores' official APIs, every
 * 6 hours (Istanbul time). Needs the Blaze plan. Until a store's source is
 * connected (see src/sources), its prices are left as they are. Each run is
 * recorded in `syncLogs` and `storeStatus` for the admin panel.
 */
export const updatePrices = onSchedule(
  {
    schedule: "every 6 hours",
    timeZone: "Europe/Istanbul",
    secrets: allSecrets,
    timeoutSeconds: 540,
    memory: "512MiB",
    retryCount: 0,
  },
  async () => {
    const result = await runSync("schedule", "system");
    logger.info("Prices updated", { ...result });
  },
);

// ── Admin panel (lib/admin) ─────────────────────────────────────────────
export { adminInvite, adminRemove, adminSetRole } from "./admin/team.js";
export { adminLoginCheck, adminLoginFailed, adminSessionStart, adminUnlock } from "./admin/security.js";
export {
  adminDeleteUser,
  adminExportUser,
  adminGetUser,
  adminListUsers,
  adminNote,
  adminSetUserDisabled,
} from "./admin/users.js";
export * from "./admin/auditTriggers.js";
export { adminSyncNow } from "./admin/sync.js";
export { adminImportAliexpress, importAliexpressDaily } from "./admin/aliexpress.js";
export { recordPriceHistory } from "./admin/priceHistory.js";
export { adminCheckLinks } from "./admin/links.js";
export { adminRefreshStats, rollupStats } from "./admin/stats.js";
export { adminBackupNow, adminListBackups, backupFirestore } from "./admin/backups.js";
export { weeklySummary } from "./admin/weekly.js";
