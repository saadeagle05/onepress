import assert from "node:assert/strict";
import { describe, it } from "node:test";

import { bestOffer, isValidQuote, planUpdate } from "../src/pricing.js";

const old = new Date("2026-12-01T00:00:00Z");
const now = new Date("2026-12-03T12:00:00Z");

const product = (prices: Record<string, unknown>, extra = {}) => ({
  name: "Linen shirt",
  prices,
  lowestPrice: 500,
  lowestStore: "amazon",
  ...extra,
});
const entry = (price: number, more = {}) => ({
  price,
  currency: "TRY",
  url: "https://example.com/item",
  inStock: true,
  updatedAt: old,
  ...more,
});

describe("bestOffer (same rule as Product.bestOffer in the app)", () => {
  it("picks the cheapest store in stock", () => {
    const best = bestOffer({
      amazon: entry(500),
      trendyol: entry(400, { inStock: false }),
      shein: entry(450),
    });
    assert.equal(best?.store, "shein");
  });

  it("falls back to the cheapest of all when none is in stock", () => {
    const best = bestOffer({
      amazon: entry(500, { inStock: false }),
      trendyol: entry(400, { inStock: false }),
    });
    assert.equal(best?.store, "trendyol");
  });

  it("on a tie, the first store in app order wins", () => {
    assert.equal(
      bestOffer({ shein: entry(300), trendyol: entry(300) })?.store,
      "trendyol",
    );
  });
});

describe("planUpdate", () => {
  it("returns null when no store answered", () => {
    assert.equal(planUpdate(product({ amazon: entry(500) }), {}, now), null);
    assert.equal(
      planUpdate(product({ amazon: entry(500) }), { amazon: null }, now),
      null,
    );
  });

  it("updates price, stock and time, and recalculates the lowest price", () => {
    const u = planUpdate(
      product({ amazon: entry(500), trendyol: entry(520) }),
      { trendyol: { price: 480, inStock: true } },
      now,
    )!;
    assert.equal(u.prices.trendyol?.price, 480);
    assert.equal(u.prices.trendyol?.updatedAt, now);
    assert.equal(u.prices.trendyol?.currency, "TRY");
    assert.equal(u.prices.amazon?.updatedAt, old, "unanswered store kept");
    assert.equal(u.lowestPrice, 480);
    assert.equal(u.lowestStore, "trendyol");
    assert.deepEqual(u.stores, ["amazon", "trendyol"]);
    assert.equal(u.updatedAt, now);
  });

  it("skips out-of-stock stores for the lowest price", () => {
    const u = planUpdate(
      product({ amazon: entry(500), shein: entry(450) }),
      { shein: { price: 300, inStock: false } },
      now,
    )!;
    assert.equal(u.prices.shein?.inStock, false);
    assert.equal(u.lowestStore, "amazon");
    assert.equal(u.lowestPrice, 500);
  });

  it("never adds a store the product isn't sold at", () => {
    const u = planUpdate(
      product({ amazon: entry(500) }),
      { amazon: { price: 490, inStock: true }, shein: { price: 1, inStock: true } },
      now,
    )!;
    assert.deepEqual(Object.keys(u.prices), ["amazon"]);
    assert.deepEqual(u.stores, ["amazon"]);
  });

  it("ignores unusable quotes", () => {
    for (const bad of [
      { price: 0, inStock: true },
      { price: -5, inStock: true },
      { price: Number.NaN, inStock: true },
      { price: 100 },
      { price: 100, inStock: true, url: "http://insecure.example" },
    ]) {
      assert.equal(isValidQuote(bad), false, JSON.stringify(bad));
      assert.equal(
        planUpdate(product({ amazon: entry(500) }), { amazon: bad as never }, now),
        null,
      );
    }
  });

  it("keeps extra fields such as the store's product id, and the old url", () => {
    const u = planUpdate(
      product({ amazon: entry(500, { asin: "B0TEST" }) }),
      { amazon: { price: 490, inStock: true } },
      now,
    )!;
    assert.equal(u.prices.amazon?.asin, "B0TEST");
    assert.equal(u.prices.amazon?.url, "https://example.com/item");
  });

  it("sets and clears the sale price", () => {
    const onSale = planUpdate(
      product({ amazon: entry(500) }, { lowestPrice: 500 }),
      { amazon: { price: 500, inStock: true, originalPrice: 700 } },
      now,
    )!;
    assert.equal(onSale.prices.amazon?.originalPrice, 700);
    assert.equal(onSale.onSale, true);

    const ended = planUpdate(
      product({ amazon: entry(500, { originalPrice: 700 }) }, { lowestPrice: 500 }),
      { amazon: { price: 500, inStock: true } },
      now,
    )!;
    assert.equal("originalPrice" in ended.prices.amazon!, false);
    assert.equal(ended.onSale, false);
  });

  it("records a price drop and clears it when the price goes back up", () => {
    const dropped = planUpdate(
      product({ amazon: entry(500) }, { lowestPrice: 500 }),
      { amazon: { price: 450, inStock: true } },
      now,
    )!;
    assert.equal(dropped.previousPrice, 500);
    assert.equal(dropped.onSale, true);

    const back = planUpdate(
      product({ amazon: entry(450) }, { lowestPrice: 450, previousPrice: 500 }),
      { amazon: { price: 520, inStock: true } },
      now,
    )!;
    assert.equal(back.previousPrice, null);
    assert.equal(back.onSale, false);
  });
});
