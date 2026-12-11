import type { Quote, StoreKey, StorePrice } from "../pricing.js";

/** A product a store is asked about. */
export interface QuoteRequest {
  /** The product's document id (`p01`). */
  productId: string;
  name: string;
  brand: string;
  /**
   * The product's current entry for this store, `prices.<store>`. Besides
   * `url` it is the place for the store's own id for the product (for
   * example `prices.amazon.asin`), added when the product is.
   */
  entry: StorePrice;
}

/**
 * Where one store's prices come from: that store's official API or partner
 * feed. Never scrape store websites.
 */
export interface PriceSource {
  readonly store: StoreKey;

  /** Whether this source really asks the store (shown in the admin). */
  readonly connected?: boolean;

  /**
   * Current prices for [items]. The map is keyed by product id; leave out a
   * product you have no answer for (unknown, or the store didn't say) and it
   * keeps its old price. Throwing skips this store for the whole run; the
   * other stores still update.
   */
  quote(items: QuoteRequest[]): Promise<Map<string, Quote>>;
}

/** A source that isn't connected yet: it answers nothing, so prices stay. */
export class NotConnectedSource implements PriceSource {
  readonly connected = false;
  constructor(readonly store: StoreKey) {}

  async quote(): Promise<Map<string, Quote>> {
    return new Map();
  }
}
