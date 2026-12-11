import { getApp } from "firebase-admin/app";
import { getStorage } from "firebase-admin/storage";
import { onCall } from "firebase-functions/v2/https";
import { onSchedule } from "firebase-functions/v2/scheduler";

import { audit, db, requireRole } from "./common.js";

/**
 * Daily Firestore backup: a managed export of the whole database to
 * gs://<bucket>/firestore/<date>/, where <bucket> is settings/private
 * `backupBucket` (default "<project>-backups"). One-time set-up and how to
 * restore are in the README admin guide.
 */
function projectId(): string {
  return process.env.GCLOUD_PROJECT ?? process.env.GCP_PROJECT ?? getApp().options.projectId ?? "";
}

async function bucketName(): Promise<string> {
  const settings = await db().collection("settings").doc("private").get();
  const name = settings.get("backupBucket");
  return typeof name === "string" && name ? name : `${projectId()}-backups`;
}

async function accessToken(): Promise<string> {
  const credential = getApp().options.credential;
  if (!credential) throw new Error("No credential");
  return (await credential.getAccessToken()).access_token;
}

export async function exportFirestore(): Promise<string> {
  const bucket = await bucketName();
  const prefix = `gs://${bucket}/firestore/${new Date().toISOString().slice(0, 19).replace(/[:]/g, "-")}`;
  const res = await fetch(
    `https://firestore.googleapis.com/v1/projects/${projectId()}/databases/(default):exportDocuments`,
    {
      method: "POST",
      headers: { authorization: `Bearer ${await accessToken()}`, "content-type": "application/json" },
      body: JSON.stringify({ outputUriPrefix: prefix }),
    },
  );
  if (!res.ok) throw new Error(`Export failed: ${res.status} ${await res.text()}`);
  return prefix;
}

export const backupFirestore = onSchedule(
  { schedule: "every day 03:00", timeZone: "Europe/Istanbul", region: "europe-west1" },
  async () => {
    const settings = await db().collection("settings").doc("private").get();
    if (settings.get("backupsEnabled") === false) return;
    try {
      const prefix = await exportFirestore();
      await db().collection("syncLogs").add({ trigger: "backup", ok: true, target: prefix, startedAt: new Date() });
    } catch (e) {
      await db().collection("syncLogs").add({ trigger: "backup", ok: false, errors: [String(e).slice(0, 300)], startedAt: new Date() });
      throw e;
    }
  },
);

/** The backups in the bucket, newest first (owners). */
export const adminListBackups = onCall({ region: "europe-west1" }, async (request) => {
  requireRole(request, ["owner"]);
  const bucket = await bucketName();
  try {
    const [, , response] = await getStorage().bucket(bucket).getFiles({
      prefix: "firestore/",
      delimiter: "/",
      autoPaginate: false,
    });
    const prefixes = ((response as { prefixes?: string[] } | undefined)?.prefixes ?? []).sort().reverse();
    return { bucket, backups: prefixes.map((p) => `gs://${bucket}/${p}`) };
  } catch (e) {
    return { bucket, backups: [], error: String(e).slice(0, 300) };
  }
});

/** "Back up now" (owners). */
export const adminBackupNow = onCall({ region: "europe-west1" }, async (request) => {
  const me = requireRole(request, ["owner"]);
  const prefix = await exportFirestore();
  await audit({ by: me.uid, action: "settings.backupNow", target: prefix });
  return { prefix };
});
