import type { Quote } from "../pricing.js";
import type { PriceSource, QuoteRequest } from "./source.js";

export interface AmazonKeys {
  credentialId: string;
  credentialSecret: string;
  partnerTag: string;
}

/**
 * Amazon.com.tr prices through Amazon's official Creators API, which
 * OnePress can use once the Associates account is eligible. No scraping.
 *
 * TODO(amazon): once approved,
 *  1. store each product's ASIN as `prices.amazon.asin` when adding it;
 *  2. call the Creators API's item lookup for up to its batch limit of ASINs
 *     per request, signed with [keys], marketplace www.amazon.com.tr;
 *  3. map each item to a Quote: price in TRY, inStock from availability,
 *     originalPrice from the saving's basis price, url = the item's
 *     affiliate link (it carries the partner tag);
 *  4. respect the API's request-rate limits.
 */
export class AmazonSource implements PriceSource {
  /** Set to true once quote() really asks the store. */
  readonly connected = false;
  readonly store = "amazon" as const;

  constructor(private readonly keys: AmazonKeys) {}

  async quote(items: QuoteRequest[]): Promise<Map<string, Quote>> {
    void this.keys;
    void items;
    return new Map(); // Not connected yet: prices stay as they are.
  }
}
