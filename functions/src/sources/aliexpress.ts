import type { Quote } from "../pricing.js";
import { AliExpressClient, hasKeys, money, type AliExpressKeys, type AliProduct } from "./aliexpressApi.js";
import type { PriceSource, QuoteRequest } from "./source.js";

/**
 * The delivery countries of the East Africa shop (ShopCountry in
 * lib/app/market.dart): Kenya, Djibouti, Somalia (Somaliland shoppers use
 * Somalia, as AliExpress does) and Ethiopia. Each product keeps the ones it
 * ships to in `shipsTo`.
 */
export const ALIEXPRESS_COUNTRIES = ["KE", "DJ", "SO", "ET"] as const;
/** The default country a product's price is asked for. */
export const ALIEXPRESS_SHIP_TO = "KE";
export const ALIEXPRESS_CURRENCY = "USD";

/** The [Quote] for one product from the affiliate API, or null if unusable. */
export function quoteFrom(p: AliProduct): Quote | null {
  const price = money(p.target_sale_price);
  if (price === null) return null;
  const original = money(p.target_original_price);
  const url = p.promotion_link ?? p.product_detail_url;
  return {
    price,
    // The API only returns products that are on sale and ship to the
    // country asked for.
    inStock: true,
    ...(original !== null && original > price ? { originalPrice: original } : {}),
    ...(url && url.startsWith("https://") ? { url } : {}),
  };
}

/**
 * AliExpress prices through the official affiliate API (AliExpress
 * Portals): current price in US dollars and a fresh affiliate link. Each
 * product keeps its AliExpress id in `prices.aliexpress.productId` and the
 * country its price is for in `prices.aliexpress.shipTo` (Kenya if
 * missing), both written by the importer.
 */
export class AliExpressSource implements PriceSource {
  readonly store = "aliexpress" as const;
  readonly connected: boolean;
  private readonly client: AliExpressClient;

  constructor(keys: AliExpressKeys, client?: AliExpressClient) {
    this.connected = hasKeys(keys);
    this.client = client ?? new AliExpressClient(keys);
  }

  async quote(items: QuoteRequest[]): Promise<Map<string, Quote>> {
    const out = new Map<string, Quote>();
    if (!this.connected) return out; // No keys yet: prices stay.
    // AliExpress id → our product id, per price country.
    const byCountry = new Map<string, Map<string, string>>();
    for (const item of items) {
      const id = item.entry.productId;
      if (typeof id !== "string" && typeof id !== "number") continue;
      const shipTo = typeof item.entry.shipTo === "string" ? item.entry.shipTo : ALIEXPRESS_SHIP_TO;
      if (!byCountry.has(shipTo)) byCountry.set(shipTo, new Map());
      byCountry.get(shipTo)!.set(String(id), item.productId);
    }
    for (const [shipTo, byAliId] of byCountry) {
      const ids = [...byAliId.keys()];
      for (let i = 0; i < ids.length; i += 20) {
        const products = await this.client.productDetails({
          ids: ids.slice(i, i + 20),
          shipTo,
          currency: ALIEXPRESS_CURRENCY,
        });
        for (const p of products) {
          const ours = byAliId.get(String(p.product_id));
          const q = ours ? quoteFrom(p) : null;
          if (ours && q) out.set(ours, q);
        }
      }
    }
    return out;
  }
}
