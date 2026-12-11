import type { Quote } from "../pricing.js";
import type { PriceSource, QuoteRequest } from "./source.js";

/**
 * Trendyol prices from Trendyol's official affiliate / partner product feed
 * or API. No scraping.
 *
 * TODO(trendyol): once OnePress has partner access,
 *  1. store each product's Trendyol id as `prices.trendyol.productId`;
 *  2. look the ids up with [apiKey];
 *  3. map each answer to a Quote (TRY price, stock, sale price, affiliate
 *     link).
 */
export class TrendyolSource implements PriceSource {
  /** Set to true once quote() really asks the store. */
  readonly connected = false;
  readonly store = "trendyol" as const;

  constructor(private readonly apiKey: string) {}

  async quote(items: QuoteRequest[]): Promise<Map<string, Quote>> {
    void this.apiKey;
    void items;
    return new Map(); // Not connected yet: prices stay as they are.
  }
}
