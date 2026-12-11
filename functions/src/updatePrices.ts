import type { Firestore, QueryDocumentSnapshot } from "firebase-admin/firestore";
import { FieldPath } from "firebase-admin/firestore";

import { planUpdate, readPrices, type Quote, type StoreKey } from "./pricing.js";
import type { PriceSource, QuoteRequest } from "./sources/source.js";

export interface UpdateStats {
  /** Products read. */
  products: number;
  /** Products whose prices were written. */
  updated: number;
  /** Writes skipped because the product changed during the run. */
  conflicts: number;
  /** Writes that failed for another reason, after retries. */
  failedWrites: number;
  /** Stores whose lookup failed in at least one page. */
  failedStores: StoreKey[];
}

export interface UpdateOptions {
  now?: () => Date;
  /** Products read and quoted at a time. */
  pageSize?: number;
  log?: (message: string, data?: Record<string, unknown>) => void;
}

/**
 * Asks every [sources] store for the current prices of every product in
 * `products` and writes what changed: `prices.<store>` (price, inStock,
 * updatedAt, ...), `stores`, `lowestPrice`, `lowestStore`, `onSale`,
 * `previousPrice` and `updatedAt`.
 *
 * Products are read a page at a time. Each write only goes through if the
 * product wasn't changed since it was read (for example by the seed
 * script), so nothing newer is overwritten; that product just waits for the
 * next run.
 */
export async function updateAllPrices(
  db: Firestore,
  sources: PriceSource[],
  { now = () => new Date(), pageSize = 100, log = () => {} }: UpdateOptions = {},
): Promise<UpdateStats> {
  const stats: UpdateStats = {
    products: 0,
    updated: 0,
    conflicts: 0,
    failedWrites: 0,
    failedStores: [],
  };
  const writer = db.bulkWriter();
  // FAILED_PRECONDITION: the product changed since it was read. Not retried.
  const changedSinceRead = 9;
  writer.onWriteError(
    (error) => error.code !== changedSinceRead && error.failedAttempts < 3,
  );

  const products = db.collection("products");
  let last: QueryDocumentSnapshot | undefined;
  for (;;) {
    let query = products.orderBy(FieldPath.documentId()).limit(pageSize);
    if (last) query = query.startAfter(last);
    const page = await query.get();
    if (page.empty) break;
    last = page.docs[page.docs.length - 1];
    stats.products += page.size;

    const quotes = await quotePage(page.docs, sources, stats, log);
    const time = now();
    for (const doc of page.docs) {
      const update = planUpdate(doc.data(), quotes.get(doc.id) ?? {}, time);
      if (update === null) continue;
      void writer
        .update(doc.ref, { ...update }, { lastUpdateTime: doc.updateTime })
        .then(
          () => stats.updated++,
          (error: { code?: number }) => {
            if (error.code === changedSinceRead) stats.conflicts++;
            else stats.failedWrites++;
          },
        );
    }
    if (page.size < pageSize) break;
  }
  await writer.close();
  return stats;
}

/** Each store's quotes for one page of products: id → store → quote. */
async function quotePage(
  docs: QueryDocumentSnapshot[],
  sources: PriceSource[],
  stats: UpdateStats,
  log: NonNullable<UpdateOptions["log"]>,
): Promise<Map<string, Partial<Record<StoreKey, Quote>>>> {
  const out = new Map<string, Partial<Record<StoreKey, Quote>>>();
  await Promise.all(
    sources.map(async (source) => {
      const requests: QuoteRequest[] = [];
      for (const doc of docs) {
        const data = doc.data();
        const entry = readPrices(data)[source.store];
        if (entry === undefined) continue; // Not sold there.
        requests.push({
          productId: doc.id,
          name: typeof data.name === "string" ? data.name : "",
          brand: typeof data.brand === "string" ? data.brand : "",
          entry,
        });
      }
      if (requests.length === 0) return;
      try {
        const answers = await source.quote(requests);
        for (const [id, quote] of answers) {
          const forProduct = out.get(id) ?? {};
          forProduct[source.store] = quote;
          out.set(id, forProduct);
        }
      } catch (e) {
        // One store being down doesn't stop the others.
        if (!stats.failedStores.includes(source.store)) {
          stats.failedStores.push(source.store);
        }
        log(`${source.store} lookup failed`, { error: String(e) });
      }
    }),
  );
  return out;
}
