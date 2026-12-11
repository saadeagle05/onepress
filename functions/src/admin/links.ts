import { FieldValue } from "firebase-admin/firestore";
import { onCall } from "firebase-functions/v2/https";

import { STORES } from "../pricing.js";
import { db, EDITORS, requireRole } from "./common.js";

/**
 * Broken link checker: opens every store link (from the server, so the
 * browser's cross-site limits don't apply) and records the answer in
 * `linkChecks/{productId}_{store}`. Stores sometimes block robots with 403
 * or 503; those are marked "blocked", not broken.
 */
export const adminCheckLinks = onCall(
  { region: "europe-west1", timeoutSeconds: 540, memory: "512MiB" },
  async (request) => {
    requireRole(request, EDITORS);
    const ids: string[] | undefined = Array.isArray(request.data?.productIds)
      ? request.data.productIds.slice(0, 300).map(String)
      : undefined;
    const docs = ids
      ? (await db().getAll(...ids.map((id) => db().collection("products").doc(id)))).filter((d) => d.exists)
      : (await db().collection("products").limit(300).get()).docs;

    const jobs: { productId: string; store: string; url: string }[] = [];
    for (const d of docs) {
      for (const s of STORES) {
        const url = d.get(`prices.${s}.url`);
        if (typeof url === "string" && url.startsWith("http")) jobs.push({ productId: d.id, store: s, url });
      }
    }

    const results = { checked: 0, ok: 0, broken: 0, blocked: 0 };
    const check = async (j: (typeof jobs)[number]) => {
      let status = 0;
      let error = "";
      try {
        const res = await fetch(j.url, {
          method: "GET",
          redirect: "follow",
          signal: AbortSignal.timeout(10000),
          headers: { "user-agent": "Mozilla/5.0 (OnePress link checker)" },
        });
        status = res.status;
        await res.body?.cancel();
      } catch (e) {
        error = String(e).slice(0, 200);
      }
      const state = status >= 200 && status < 400 ? "ok"
        : status === 403 || status === 429 || status === 503 ? "blocked"
        : "broken";
      results.checked++;
      results[state]++;
      await db().collection("linkChecks").doc(`${j.productId}_${j.store}`).set({
        productId: j.productId,
        store: j.store,
        url: j.url,
        status,
        state,
        error,
        checkedAt: FieldValue.serverTimestamp(),
      });
    };
    // Eight at a time, so no store sees a burst.
    for (let i = 0; i < jobs.length; i += 8) {
      await Promise.all(jobs.slice(i, i + 8).map(check));
    }
    return results;
  },
);
