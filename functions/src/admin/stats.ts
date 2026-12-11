import { FieldValue, Timestamp } from "firebase-admin/firestore";
import { onCall } from "firebase-functions/v2/https";
import { onSchedule } from "firebase-functions/v2/scheduler";

import { STORES } from "../pricing.js";
import { ANY_ADMIN, auth, dayKey, dayStart, db, requireRole } from "./common.js";

type Counts = Record<string, number>;

const bump = (m: Counts, k: string | undefined, by = 1) => {
  const key = (k ?? "").trim() || "unknown";
  m[key] = (m[key] ?? 0) + by;
};

const top = (m: Counts, n: number) =>
  Object.entries(m)
    .sort((a, b) => b[1] - a[1])
    .slice(0, n)
    .map(([key, count]) => ({ key, count }));

/**
 * Daily totals for the dashboard and reports, in `statsDaily/{yyyy-MM-dd}`
 * (Istanbul days): visitors, sign-ups, clicks by store / product /
 * category / country / device, searches (and those with no results),
 * estimated earnings, and a snapshot of the catalogue.
 *
 * Reads the raw `sessions`, `clicks` and `searches` of the day, so its cost
 * grows with traffic; fine for a young shop. At scale, switch the shop to
 * Google Analytics and import from there instead.
 */
export async function rollupDay(key: string) {
  const from = Timestamp.fromDate(dayStart(key));
  const to = Timestamp.fromDate(new Date(dayStart(key).getTime() + 86400000));
  const inDay = (c: string, field: string) =>
    db().collection(c).where(field, ">=", from).where(field, "<", to);

  const [sessions, clicks, searches, products, storeDocs] = await Promise.all([
    inDay("sessions", "startedAt").select("country", "device").get(),
    inDay("clicks", "createdAt").select("store", "productId", "category", "country", "device", "source").get(),
    inDay("searches", "createdAt").select("q", "results").get(),
    db().collection("products").select("stores", "prices", "category", "featured", "demo", "imageUrl", "images").get(),
    db().collection("stores").get(),
  ]);

  const countries: Counts = {};
  const devices: Counts = {};
  for (const s of sessions.docs) {
    bump(countries, s.get("country"));
    bump(devices, s.get("device"));
  }

  const clicksByStore: Counts = {};
  const clicksByProduct: Counts = {};
  const clicksByCategory: Counts = {};
  const clickCountries: Counts = {};
  const clickDevices: Counts = {};
  for (const c of clicks.docs) {
    bump(clicksByStore, c.get("store"));
    bump(clicksByProduct, c.get("productId"));
    bump(clicksByCategory, c.get("category"));
    bump(clickCountries, c.get("country"));
    bump(clickDevices, c.get("device"));
  }

  const queries: Counts = {};
  const noResults: Counts = {};
  for (const s of searches.docs) {
    const q = String(s.get("q") ?? "").trim().toLowerCase();
    if (!q) continue;
    bump(queries, q);
    if (s.get("results") === 0) bump(noResults, q);
  }

  // Sign-ups that day, and all accounts.
  let signups = 0;
  let users = 0;
  let pageToken: string | undefined;
  do {
    const page = await auth().listUsers(1000, pageToken);
    for (const u of page.users) {
      users++;
      if (u.metadata.creationTime && dayKey(new Date(u.metadata.creationTime)) === key) signups++;
    }
    pageToken = page.pageToken;
  } while (pageToken);

  // The catalogue right now.
  const perStore: Counts = {};
  let outOfStock = 0;
  for (const p of products.docs) {
    for (const s of (p.get("stores") as string[] | undefined) ?? []) bump(perStore, s);
    const prices = (p.get("prices") ?? {}) as Record<string, { inStock?: boolean }>;
    const offers = Object.values(prices);
    if (offers.length > 0 && offers.every((o) => o?.inStock === false)) outOfStock++;
  }

  // Estimated affiliate earnings: clicks × conversion rate × average order
  // × commission, with each store's numbers from the Stores page.
  const rates = Object.fromEntries(storeDocs.docs.map((d) => [d.id, d.data()]));
  let estimated = 0;
  const estimatedByStore: Counts = {};
  for (const s of STORES) {
    const r = rates[s] ?? {};
    const value = (clicksByStore[s] ?? 0) * (Number(r.conversionRate) || 0.02) *
      (Number(r.averageOrder) || 600) * (Number(r.commissionRate) || 0.05);
    estimatedByStore[s] = Math.round(value * 100) / 100;
    estimated += value;
  }

  const doc = {
    day: key,
    visitors: sessions.size,
    countries,
    devices,
    signups,
    users,
    clicks: clicks.size,
    clicksByStore,
    topProducts: top(clicksByProduct, 20),
    clicksByCategory,
    clickCountries,
    clickDevices,
    searches: searches.size,
    topSearches: top(queries, 30),
    noResultSearches: top(noResults, 30),
    estimatedEarnings: Math.round(estimated * 100) / 100,
    estimatedByStore,
    products: products.size,
    productsPerStore: perStore,
    outOfStock,
    updatedAt: FieldValue.serverTimestamp(),
  };
  await db().collection("statsDaily").doc(key).set(doc);
  return doc;
}

/** Every 30 minutes: today and yesterday (late events still land). */
export const rollupStats = onSchedule(
  { schedule: "every 30 minutes", timeZone: "Europe/Istanbul", region: "europe-west1", memory: "512MiB" },
  async () => {
    const now = new Date();
    await rollupDay(dayKey(now));
    await rollupDay(dayKey(new Date(now.getTime() - 86400000)));
  },
);

/**
 * "Refresh" on the dashboard; with `days`, rebuilds that many past days
 * (up to 90), for example after the first deploy.
 */
export const adminRefreshStats = onCall(
  { region: "europe-west1", timeoutSeconds: 540, memory: "512MiB" },
  async (request) => {
    requireRole(request, ANY_ADMIN);
    const days = Math.min(Math.max(Number(request.data?.days) || 1, 1), 90);
    const now = Date.now();
    for (let i = 0; i < days; i++) await rollupDay(dayKey(new Date(now - i * 86400000)));
    return { ok: true, days };
  },
);
