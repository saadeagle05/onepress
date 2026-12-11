import type { Quote } from "../pricing.js";
import type { PriceSource, QuoteRequest } from "./source.js";

/**
 * SHEIN prices from SHEIN's official affiliate programme feed or API. No
 * scraping.
 *
 * TODO(shein): once OnePress has affiliate access,
 *  1. store each product's SHEIN id as `prices.shein.productId`;
 *  2. look the ids up with [apiKey];
 *  3. map each answer to a Quote (TRY price, stock, sale price, affiliate
 *     link).
 */
export class SheinSource implements PriceSource {
  /** Set to true once quote() really asks the store. */
  readonly connected = false;
  readonly store = "shein" as const;

  constructor(private readonly apiKey: string) {}

  async quote(items: QuoteRequest[]): Promise<Map<string, Quote>> {
    void this.apiKey;
    void items;
    return new Map(); // Not connected yet: prices stay as they are.
  }
}
