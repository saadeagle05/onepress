import { FieldValue, type Firestore } from "firebase-admin/firestore";

import { STORE_CURRENCY } from "./pricing.js";
import { ALIEXPRESS_COUNTRIES, ALIEXPRESS_CURRENCY, quoteFrom } from "./sources/aliexpress.js";
import type { AliExpressClient, AliProduct } from "./sources/aliexpressApi.js";

/**
 * What the East Africa shop imports from AliExpress: for each clothing
 * subcategory of the app (Subcategory.name in lib/data/models/product.dart),
 * the search words to ask AliExpress for. Each search is made once per
 * delivery country ([ALIEXPRESS_COUNTRIES]); only products that ship there
 * come back, best sellers first.
 *
 * Unbranded search words on purpose: no brand names, so no fakes of
 * protected brands are imported (see the research report).
 */
export const ALIEXPRESS_CATALOG: Record<string, { gender: "women" | "men"; keywords: string }> = {
  womenDresses: { gender: "women", keywords: "women maxi dress" },
  womenJeans: { gender: "women", keywords: "women high waist jeans" },
  womenActivewear: { gender: "women", keywords: "women activewear set" },
  womenHandbags: { gender: "women", keywords: "women handbag" },
  womenShoes: { gender: "women", keywords: "women sandals" },
  womenCoats: { gender: "women", keywords: "women jacket" },
  menJeans: { gender: "men", keywords: "men straight jeans" },
  menShirts: { gender: "men", keywords: "men cotton t shirt" },
  menOvershirts: { gender: "men", keywords: "men overshirt" },
  menSportswear: { gender: "men", keywords: "men tracksuit" },
  menShoes: { gender: "men", keywords: "men sneakers" },
  menAccessories: { gender: "men", keywords: "men leather wallet" },
};

/** The section of a subcategory name: "womenDresses" → "women". */
const sectionOf = (sub: string) => (sub.startsWith("women") ? "women" : "men");

/** The product document id for an AliExpress product. */
export const docId = (p: AliProduct) => `ae_${String(p.product_id).replace(/[^0-9A-Za-z_-]/g, "")}`;

/** "96.5%" → 4.8 (out of 5); null when missing. */
export function ratingFrom(rate: unknown): number | null {
  const pct = Number.parseFloat(String(rate ?? "").replace("%", ""));
  if (!Number.isFinite(pct) || pct <= 0) return null;
  return Math.round(Math.min(pct, 100) / 20 * 10) / 10;
}

/**
 * The new product document for [p] in [subcategory], in the shape of
 * lib/services/product_document.dart, or null when the product can't be
 * used (no price, title, picture or https link). [shipsTo]: the delivery
 * countries it was found for; the first is the one its price is for.
 */
export function productDoc(
  p: AliProduct,
  subcategory: string,
  now: Date,
  shipsTo: string[] = ["KE"],
): Record<string, unknown> | null {
  const quote = quoteFrom(p);
  const title = (p.product_title ?? "").trim();
  const image = p.product_main_image_url ?? "";
  if (!quote || !quote.url || title === "" || !image.startsWith("https://")) return null;
  const entry = {
    price: quote.price,
    currency: STORE_CURRENCY.aliexpress,
    url: quote.url,
    inStock: true,
    updatedAt: now,
    productId: String(p.product_id),
    shipTo: shipsTo[0],
    ...(quote.originalPrice !== undefined ? { originalPrice: quote.originalPrice } : {}),
  };
  const rating = ratingFrom(p.evaluate_rate);
  const gallery = (p.product_small_image_urls?.string ?? []).filter((u) => u.startsWith("https://")).slice(0, 6);
  return {
    name: title.slice(0, 160),
    brand: (p.shop_name ?? "").trim().slice(0, 60) || "AliExpress",
    category: sectionOf(subcategory),
    subcategory,
    gender: ALIEXPRESS_CATALOG[subcategory]?.gender ?? sectionOf(subcategory),
    imageUrl: image,
    ...(gallery.length > 0 ? { images: gallery } : {}),
    colors: [],
    sizes: [],
    prices: { aliexpress: entry },
    stores: ["aliexpress"],
    lowestPrice: quote.price,
    lowestStore: "aliexpress",
    onSale: quote.originalPrice !== undefined,
    previousPrice: null,
    // The shop orders lists by these two, and Firestore leaves out a
    // document that lacks the field it orders by: so always written.
    rating: rating ?? 0,
    reviewCount: 0,
    ...(typeof p.lastest_volume === "number" ? { trending: p.lastest_volume >= 100 } : {}),
    source: "aliexpress",
    market: "eastAfrica",
    shipsTo,
    createdAt: now,
    updatedAt: now,
  };
}

export interface ImportStats {
  /** Products AliExpress returned. */
  found: number;
  /** New products added. */
  added: number;
  /** Already in the shop: only new delivery countries are added to them. */
  existing: number;
  /** Returned but unusable (no price, picture or link). */
  skipped: number;
  /** Searches that failed, as "subcategory/country". */
  failed: string[];
  /** Products found per delivery country, to see where AliExpress ships. */
  byCountry: Record<string, number>;
}

/**
 * Adds new AliExpress products to `products`: up to [perSubcategory] best
 * sellers per subcategory of [ALIEXPRESS_CATALOG] and delivery country.
 * Each product records the countries it was found for in `shipsTo`.
 * Products already in the shop only get new countries added (their prices
 * are refreshed by the scheduled price update, and admin edits are kept).
 */
export async function importAliExpress(
  db: Firestore,
  client: AliExpressClient,
  {
    perSubcategory = 20,
    countries = [...ALIEXPRESS_COUNTRIES],
    now = () => new Date(),
    only,
    log = () => {},
  }: {
    perSubcategory?: number;
    countries?: string[];
    now?: () => Date;
    only?: string[];
    log?: (message: string, data?: Record<string, unknown>) => void;
  } = {},
): Promise<ImportStats> {
  const stats: ImportStats = { found: 0, added: 0, existing: 0, skipped: 0, failed: [], byCountry: {} };
  for (const c of countries) stats.byCountry[c] = 0;
  const products = db.collection("products");
  // A product found under two subcategories is added once, to the first.
  const seen = new Set<string>();
  for (const [sub, { keywords }] of Object.entries(ALIEXPRESS_CATALOG)) {
    if (only && !only.includes(sub)) continue;
    // This subcategory's products, with the countries each was found for.
    const found = new Map<string, { product: AliProduct; countries: string[] }>();
    for (const shipTo of countries) {
      let results: AliProduct[];
      try {
        results = await client.searchProducts({
          keywords,
          shipTo,
          currency: ALIEXPRESS_CURRENCY,
          pageSize: perSubcategory,
        });
      } catch (e) {
        stats.failed.push(`${sub}/${shipTo}`);
        log(`aliexpress: ${sub} search for ${shipTo} failed`, { error: String(e) });
        continue;
      }
      stats.found += results.length;
      stats.byCountry[shipTo] = (stats.byCountry[shipTo] ?? 0) + results.length;
      for (const p of results) {
        const id = docId(p);
        const hit = found.get(id);
        if (hit) {
          if (!hit.countries.includes(shipTo)) hit.countries.push(shipTo);
        } else {
          found.set(id, { product: p, countries: [shipTo] });
        }
      }
    }
    const time = now();
    const docs: { id: string; data: Record<string, unknown>; countries: string[] }[] = [];
    for (const [id, { product, countries: shipsTo }] of found) {
      const data = productDoc(product, sub, time, shipsTo);
      if (data === null) {
        stats.skipped++;
        continue;
      }
      if (seen.has(id)) continue;
      seen.add(id);
      docs.push({ id, data, countries: shipsTo });
    }
    if (docs.length === 0) continue;
    const refs = docs.map((d) => products.doc(d.id));
    const snaps = await db.getAll(...refs);
    const batch = db.batch();
    snaps.forEach((snap, i) => {
      if (snap.exists) {
        stats.existing++;
        batch.update(refs[i], { shipsTo: FieldValue.arrayUnion(...docs[i].countries) });
      } else {
        batch.create(refs[i], docs[i].data);
        stats.added++;
      }
    });
    await batch.commit();
  }
  return stats;
}
