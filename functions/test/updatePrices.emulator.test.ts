/**
 * Runs the whole update against the Firestore emulator:
 *   npm run test:emulator
 * Skipped when no emulator is running.
 */
import assert from "node:assert/strict";
import { after, before, describe, it } from "node:test";

import { deleteApp, initializeApp, type App } from "firebase-admin/app";
import { getFirestore, type Firestore, Timestamp } from "firebase-admin/firestore";

import type { Quote, StoreKey } from "../src/pricing.js";
import type { PriceSource, QuoteRequest } from "../src/sources/source.js";
import { NotConnectedSource } from "../src/sources/source.js";
import { updateAllPrices } from "../src/updatePrices.js";

const emulator = process.env.FIRESTORE_EMULATOR_HOST;

class FakeSource implements PriceSource {
  asked: QuoteRequest[] = [];
  constructor(
    readonly store: StoreKey,
    private readonly answers: Record<string, Quote>,
    private readonly fail = false,
  ) {}
  async quote(items: QuoteRequest[]) {
    this.asked.push(...items);
    if (this.fail) throw new Error("store down");
    return new Map(
      items.filter((i) => this.answers[i.productId]).map((i) => [i.productId, this.answers[i.productId]]),
    );
  }
}

describe("updateAllPrices (emulator)", { skip: !emulator && "no emulator" }, () => {
  let app: App;
  let db: Firestore;
  const then = new Date("2026-12-01T00:00:00Z");
  const now = new Date("2026-12-03T12:00:00Z");
  const entry = (price: number) => ({
    price, currency: "TRY", url: "https://example.com", inStock: true, updatedAt: then,
  });

  before(async () => {
    app = initializeApp({ projectId: "demo-onepress" }, "functions-test");
    db = getFirestore(app);
    const products = db.collection("products");
    const all = await products.get();
    await Promise.all(all.docs.map((d) => d.ref.delete()));
    // 250 products so paging (100 a page) is exercised.
    const batch = db.batch();
    for (let i = 0; i < 250; i++) {
      const id = `p${String(i).padStart(3, "0")}`;
      batch.set(products.doc(id), {
        name: `Product ${i}`,
        brand: "Brand",
        prices: { amazon: entry(500), trendyol: entry(520) },
        stores: ["amazon", "trendyol"],
        lowestPrice: 500,
        lowestStore: "amazon",
        onSale: false,
        updatedAt: then,
      });
    }
    await batch.commit();
  });

  after(async () => deleteApp(app));

  it("writes only answered products and keeps the rest", async () => {
    const trendyol = new FakeSource("trendyol", {
      p000: { price: 300, inStock: true },
      p249: { price: 510, inStock: false },
    });
    const shein = new FakeSource("shein", { p000: { price: 1, inStock: true } });
    const amazon = new FakeSource("amazon", {}, true);

    const stats = await updateAllPrices(db, [amazon, trendyol, shein], {
      now: () => now,
    });

    assert.equal(stats.products, 250);
    assert.equal(stats.updated, 2);
    assert.equal(stats.conflicts, 0);
    assert.deepEqual(stats.failedStores, ["amazon"]);
    assert.equal(trendyol.asked.length, 250);
    assert.equal(shein.asked.length, 0, "no product is sold on SHEIN");

    const p000 = (await db.doc("products/p000").get()).data()!;
    assert.equal(p000.prices.trendyol.price, 300);
    assert.ok((p000.prices.trendyol.updatedAt as Timestamp).toDate().getTime() === now.getTime());
    assert.equal(p000.prices.amazon.price, 500);
    assert.equal(p000.lowestPrice, 300);
    assert.equal(p000.lowestStore, "trendyol");
    assert.equal(p000.previousPrice, 500);
    assert.equal(p000.onSale, true);
    assert.equal(p000.prices.shein, undefined);

    const p249 = (await db.doc("products/p249").get()).data()!;
    assert.equal(p249.prices.trendyol.inStock, false);
    assert.equal(p249.lowestStore, "amazon");

    const p100 = (await db.doc("products/p100").get()).data()!;
    assert.ok((p100.updatedAt as Timestamp).toDate().getTime() === then.getTime(), "untouched");
  });

  it("does nothing while no store is connected", async () => {
    const before = (await db.doc("products/p001").get()).updateTime;
    const stats = await updateAllPrices(db, [
      new NotConnectedSource("amazon"),
      new NotConnectedSource("trendyol"),
      new NotConnectedSource("shein"),
    ]);
    assert.equal(stats.updated, 0);
    const afterTime = (await db.doc("products/p001").get()).updateTime;
    assert.ok(before?.isEqual(afterTime!));
  });

  it("does not overwrite a product changed during the run", async () => {
    const racing: PriceSource = {
      store: "amazon",
      async quote(items) {
        // Someone (the seed script) edits p002 while the stores are asked.
        if (items.some((i) => i.productId === "p002")) {
          await db.doc("products/p002").update({ name: "Edited meanwhile" });
        }
        return new Map(items.map((i) => [i.productId, { price: 100, inStock: true }]));
      },
    };
    const stats = await updateAllPrices(db, [racing], { now: () => now });
    assert.equal(stats.conflicts, 1);
    assert.equal(stats.updated, 249);
    const p002 = (await db.doc("products/p002").get()).data()!;
    assert.equal(p002.name, "Edited meanwhile");
    assert.equal(p002.prices.amazon.price, 500);
  });
});
