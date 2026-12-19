/**
 * Price maths for one product document, with no Firebase calls, so it can be
 * tested on its own.
 *
 * It follows the app's own rules (lib/data/models/product.dart and
 * lib/services/product_document.dart), so the function and the seed script
 * write the same fields the same way:
 *
 * - `lowestPrice` / `lowestStore`: the cheapest store that has it in stock,
 *   or the cheapest of all when no store has it. On a tie the first store in
 *   {@link STORES} order wins.
 * - `stores`: the stores in `prices`, in {@link STORES} order.
 * - `onSale`: the cheapest store has an `originalPrice`, or the lowest price
 *   is below `previousPrice`.
 */

/** Store keys, in the app's order (Store.values in store.dart). */
export const STORES = ["amazon", "trendyol", "shein", "aliexpress"] as const;
export type StoreKey = (typeof STORES)[number];

/** Turkish stores price in Turkish lira. */
export const CURRENCY = "TRY";

/**
 * Each store's currency. AliExpress is asked for US dollars: its products
 * are for the East Africa shop (see lib/app/market.dart).
 */
export const STORE_CURRENCY: Record<StoreKey, string> = {
  amazon: CURRENCY,
  trendyol: CURRENCY,
  shein: CURRENCY,
  aliexpress: "USD",
};

/** One store's entry in a product's `prices` map. */
export interface StorePrice {
  price: number;
  currency?: string;
  url?: string;
  inStock?: boolean;
  updatedAt?: unknown;
  /** Price before a sale, when the store shows one. */
  originalPrice?: number;
  /** Other fields (for example the store's own product id) are kept. */
  [field: string]: unknown;
}

export type Prices = Partial<Record<StoreKey, StorePrice>>;

/** What a store says about a product right now. */
export interface Quote {
  price: number;
  inStock: boolean;
  /** The price before a sale. Leave out when it isn't on sale. */
  originalPrice?: number;
  /** A fresh link to the product, if the store's API gives one. */
  url?: string;
}

/** The fields to write to the product document. */
export interface PriceUpdate {
  prices: Prices;
  stores: StoreKey[];
  lowestPrice: number;
  lowestStore: StoreKey;
  onSale: boolean;
  previousPrice: number | null;
  updatedAt: Date;
}

const isPrice = (v: unknown): v is number =>
  typeof v === "number" && Number.isFinite(v) && v > 0;

/** A product's `prices` map, keeping only known stores with a price. */
export function readPrices(data: Record<string, unknown>): Prices {
  const raw = data.prices;
  const out: Prices = {};
  if (raw === null || typeof raw !== "object") return out;
  for (const store of STORES) {
    const entry = (raw as Record<string, unknown>)[store];
    if (entry === null || typeof entry !== "object") continue;
    const price = (entry as Record<string, unknown>).price;
    if (typeof price !== "number") continue;
    out[store] = entry as StorePrice;
  }
  return out;
}

/** Whether [quote] can be used. Anything else counts as no answer. */
export function isValidQuote(quote: unknown): quote is Quote {
  if (quote === null || typeof quote !== "object") return false;
  const q = quote as Record<string, unknown>;
  return (
    isPrice(q.price) &&
    typeof q.inStock === "boolean" &&
    (q.originalPrice === undefined || isPrice(q.originalPrice)) &&
    (q.url === undefined || (typeof q.url === "string" && /^https:\/\//.test(q.url)))
  );
}

/** The cheapest in-stock store, or the cheapest of all if none is in stock. */
export function bestOffer(
  prices: Prices,
): { store: StoreKey; entry: StorePrice } | null {
  const all = STORES.filter((s) => prices[s] !== undefined).map((s) => ({
    store: s,
    entry: prices[s]!,
  }));
  const inStock = all.filter((o) => o.entry.inStock !== false);
  const pool = inStock.length > 0 ? inStock : all;
  let best: { store: StoreKey; entry: StorePrice } | null = null;
  for (const o of pool) {
    if (best === null || o.entry.price < best.entry.price) best = o;
  }
  return best;
}

/**
 * The new price fields for a product stored as [data], given what the
 * stores said ([quotes]). A store with no quote (no answer, an error or an
 * unusable answer) keeps its old entry, so a store that is down never wipes a
 * price or marks it out of stock. Only stores the product already lists are
 * updated: which stores sell it is decided when the product is added.
 *
 * Returns null when no store gave a usable quote: nothing to write.
 */
export function planUpdate(
  data: Record<string, unknown>,
  quotes: Partial<Record<StoreKey, Quote | null | undefined>>,
  now: Date,
): PriceUpdate | null {
  const prices = readPrices(data);
  let quoted = 0;
  const next: Prices = {};
  for (const store of STORES) {
    const old = prices[store];
    if (old === undefined) continue;
    const quote = quotes[store];
    if (!isValidQuote(quote)) {
      next[store] = old;
      continue;
    }
    quoted++;
    // Keep any extra fields (such as the store's product id); drop the old
    // sale price, since the quote says whether there is one now.
    const { originalPrice: _dropped, ...kept } = old;
    void _dropped;
    next[store] = {
      ...kept,
      price: quote.price,
      currency: STORE_CURRENCY[store],
      url: quote.url ?? old.url,
      inStock: quote.inStock,
      updatedAt: now,
      ...(quote.originalPrice !== undefined &&
      quote.originalPrice > quote.price
        ? { originalPrice: quote.originalPrice }
        : {}),
    };
  }
  if (quoted === 0) return null;

  const best = bestOffer(next)!;
  const lowestPrice = best.entry.price;

  // `previousPrice` powers the app's "price dropped" badge: set it when the
  // lowest price falls, clear it once the price is back up.
  const oldLowest = isPrice(data.lowestPrice) ? data.lowestPrice : null;
  let previousPrice = isPrice(data.previousPrice) ? data.previousPrice : null;
  if (oldLowest !== null && lowestPrice < oldLowest) {
    previousPrice = oldLowest;
  } else if (previousPrice !== null && lowestPrice >= previousPrice) {
    previousPrice = null;
  }

  return {
    prices: next,
    stores: STORES.filter((s) => next[s] !== undefined),
    lowestPrice,
    lowestStore: best.store,
    onSale:
      best.entry.originalPrice !== undefined ||
      (previousPrice !== null && previousPrice > lowestPrice),
    previousPrice,
    updatedAt: now,
  };
}
