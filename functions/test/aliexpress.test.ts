import assert from "node:assert/strict";
import { createHmac } from "node:crypto";
import { describe, it } from "node:test";

import { docId, importAliExpress, productDoc, ratingFrom } from "../src/aliexpressImport.js";
import { planUpdate } from "../src/pricing.js";
import { AliExpressSource, quoteFrom } from "../src/sources/aliexpress.js";
import {
  AliExpressClient,
  AliExpressError,
  hasKeys,
  productsIn,
  sign,
  type AliProduct,
} from "../src/sources/aliexpressApi.js";

const keys = { appKey: "12345", appSecret: "s3cret", trackingId: "onepress" };
const now = new Date("2026-12-18T12:00:00Z");

const dress: AliProduct = {
  product_id: 1005006123456789,
  product_title: "Women Floral Maxi Dress Summer Casual",
  product_main_image_url: "https://ae-pic-a1.aliexpress-media.com/kf/Sabc.jpg",
  product_small_image_urls: { string: ["https://ae-pic-a1.aliexpress-media.com/kf/S1.jpg", "http://insecure/x.jpg"] },
  target_sale_price: "12.49",
  target_original_price: "24.98",
  target_sale_price_currency: "USD",
  evaluate_rate: "96.0%",
  lastest_volume: 340,
  promotion_link: "https://s.click.aliexpress.com/e/_abc",
  shop_name: "Bloom Store",
};

/** A fake gateway: records each request and answers with [answer]. */
function fakeFetch(answer: (params: URLSearchParams) => unknown) {
  const calls: URLSearchParams[] = [];
  const f = async (_url: string, init: { body: string }) => {
    const params = new URLSearchParams(init.body);
    calls.push(params);
    return { ok: true, status: 200, json: async () => answer(params) };
  };
  return { f, calls };
}

const queryAnswer = (products: AliProduct[], code = 200) => ({
  aliexpress_affiliate_product_query_response: {
    resp_result: { resp_code: code, resp_msg: "Call succeeds", result: { products: { product: products } } },
  },
});

describe("signing", () => {
  it("HMAC-SHA256s the sorted name+value pairs, upper-case hex", () => {
    const params = { method: "m", app_key: "12345", timestamp: "1", b: "2" };
    const expected = createHmac("sha256", "s3cret").update("app_key12345b2methodmtimestamp1").digest("hex").toUpperCase();
    assert.equal(sign(params, "s3cret"), expected);
  });

  it("signs every request it sends, including method and timestamp", async () => {
    const { f, calls } = fakeFetch(() => queryAnswer([dress]));
    const client = new AliExpressClient(keys, { fetch: f, now: () => 1700000000000 });
    await client.searchProducts({ keywords: "maxi dress", shipTo: "KE", currency: "USD" });
    const sent = Object.fromEntries(calls[0]);
    const { sign: signature, ...rest } = sent;
    assert.equal(signature, sign(rest, keys.appSecret));
    assert.equal(sent.method, "aliexpress.affiliate.product.query");
    assert.equal(sent.ship_to_country, "KE");
    assert.equal(sent.target_currency, "USD");
    assert.equal(sent.tracking_id, "onepress");
    assert.equal(sent.timestamp, "1700000000000");
  });
});

describe("responses", () => {
  it("reads the product list", () => {
    assert.equal(productsIn(queryAnswer([dress]), "aliexpress_affiliate_product_query_response").length, 1);
  });

  it("treats 405 (nothing found) as an empty list", () => {
    assert.deepEqual(productsIn(queryAnswer([], 405), "aliexpress_affiliate_product_query_response"), []);
  });

  it("throws on API errors", async () => {
    const { f } = fakeFetch(() => ({ error_response: { code: "IncompleteSignature", msg: "bad sign" } }));
    const client = new AliExpressClient(keys, { fetch: f });
    await assert.rejects(client.searchProducts({ keywords: "x", shipTo: "KE", currency: "USD" }), AliExpressError);
  });
});

describe("keys", () => {
  it("counts empty and placeholder secrets as not connected", () => {
    assert.equal(hasKeys(keys), true);
    assert.equal(hasKeys({ ...keys, appSecret: "" }), false);
    assert.equal(hasKeys({ ...keys, trackingId: "placeholder" }), false);
  });
});

describe("quoteFrom", () => {
  it("uses the sale price, the original price and the affiliate link", () => {
    assert.deepEqual(quoteFrom(dress), {
      price: 12.49,
      inStock: true,
      originalPrice: 24.98,
      url: "https://s.click.aliexpress.com/e/_abc",
    });
  });

  it("returns null without a usable price", () => {
    assert.equal(quoteFrom({ ...dress, target_sale_price: "" }), null);
  });
});

describe("productDoc", () => {
  it("builds an app product document in US dollars", () => {
    const d = productDoc(dress, "womenDresses", now)!;
    assert.equal(d.name, dress.product_title);
    assert.equal(d.brand, "Bloom Store");
    assert.equal(d.category, "women");
    assert.equal(d.subcategory, "womenDresses");
    assert.equal(d.gender, "women");
    assert.deepEqual(d.stores, ["aliexpress"]);
    assert.equal(d.lowestPrice, 12.49);
    assert.equal(d.lowestStore, "aliexpress");
    assert.equal(d.onSale, true);
    assert.equal(d.rating, 4.8);
    assert.equal(d.reviewCount, 0);
    assert.equal(d.trending, true);
    assert.deepEqual(d.images, ["https://ae-pic-a1.aliexpress-media.com/kf/S1.jpg"]);
    const entry = (d.prices as Record<string, Record<string, unknown>>).aliexpress;
    assert.equal(entry.currency, "USD");
    assert.equal(entry.productId, "1005006123456789");
    assert.equal(entry.url, dress.promotion_link);
  });

  it("records the delivery countries; the price is for the first", () => {
    assert.deepEqual(productDoc(dress, "womenDresses", now)!.shipsTo, ["KE"]);
    const d = productDoc(dress, "womenDresses", now, ["DJ", "SO"])!;
    assert.deepEqual(d.shipsTo, ["DJ", "SO"]);
    assert.equal((d.prices as Record<string, Record<string, unknown>>).aliexpress.shipTo, "DJ");
  });

  it("skips products without a title, https picture or link", () => {
    assert.equal(productDoc({ ...dress, product_title: " " }, "womenDresses", now), null);
    assert.equal(productDoc({ ...dress, product_main_image_url: "http://x/y.jpg" }, "womenDresses", now), null);
    assert.equal(productDoc({ ...dress, promotion_link: undefined, product_detail_url: undefined }, "womenDresses", now), null);
  });

  it("makes safe document ids and ratings", () => {
    assert.equal(docId(dress), "ae_1005006123456789");
    assert.equal(ratingFrom("100%"), 5);
    assert.equal(ratingFrom(""), null);
  });

  it("works with the price update rules", () => {
    const d = productDoc(dress, "womenDresses", now)!;
    const u = planUpdate(d, { aliexpress: { price: 10, inStock: true } }, now)!;
    assert.equal(u.lowestPrice, 10);
    assert.equal(u.previousPrice, 12.49);
    assert.equal(u.prices.aliexpress?.currency, "USD");
    assert.equal(u.prices.aliexpress?.productId, "1005006123456789");
  });
});

describe("AliExpressSource", () => {
  it("asks for its products by AliExpress id and maps them back", async () => {
    const { f, calls } = fakeFetch(() => ({
      aliexpress_affiliate_productdetail_get_response: {
        resp_result: { resp_code: 200, result: { products: { product: [{ ...dress, target_sale_price: "11.00" }] } } },
      },
    }));
    const source = new AliExpressSource(keys, new AliExpressClient(keys, { fetch: f }));
    const quotes = await source.quote([
      { productId: "ae_1005006123456789", name: "", brand: "", entry: { price: 12.49, productId: "1005006123456789" } },
      { productId: "p01", name: "", brand: "", entry: { price: 5 } },
    ]);
    assert.equal(calls[0].get("product_ids"), "1005006123456789");
    assert.equal(calls[0].get("country"), "KE");
    assert.equal(quotes.get("ae_1005006123456789")?.price, 11);
    assert.equal(quotes.size, 1);
  });

  it("asks for each product's price in its own delivery country", async () => {
    const { f, calls } = fakeFetch(() => ({
      aliexpress_affiliate_productdetail_get_response: {
        resp_result: { resp_code: 200, result: { products: { product: [] } } },
      },
    }));
    const source = new AliExpressSource(keys, new AliExpressClient(keys, { fetch: f }));
    await source.quote([
      { productId: "a", name: "", brand: "", entry: { price: 1, productId: "1", shipTo: "SO" } },
      { productId: "b", name: "", brand: "", entry: { price: 1, productId: "2" } },
    ]);
    assert.deepEqual(calls.map((c) => c.get("country")).sort(), ["KE", "SO"]);
  });

  it("does nothing without keys", async () => {
    const source = new AliExpressSource({ appKey: "", appSecret: "", trackingId: "" });
    assert.equal(source.connected, false);
    assert.equal((await source.quote([])).size, 0);
  });
});

describe("importAliExpress", () => {
  /** Just enough Firestore for the importer: getAll, batch create/update. */
  function fakeDb(existing: string[] = []) {
    const created = new Map<string, Record<string, unknown>>();
    const updated = new Map<string, Record<string, unknown>>();
    const db = {
      collection: () => ({ doc: (id: string) => ({ id }) }),
      getAll: async (...refs: { id: string }[]) => refs.map((r) => ({ exists: existing.includes(r.id) })),
      batch: () => ({
        create: (r: { id: string }, d: Record<string, unknown>) => created.set(r.id, d),
        update: (r: { id: string }, d: Record<string, unknown>) => updated.set(r.id, d),
        commit: async () => {},
      }),
    };
    return { db: db as never, created, updated };
  }

  /** A client whose search answers per delivery country. */
  const clientFor = (byCountry: Record<string, AliProduct[]>) =>
    ({
      searchProducts: async ({ shipTo }: { shipTo: string }) => {
        if (shipTo === "XX") throw new Error("boom");
        return byCountry[shipTo] ?? [];
      },
    }) as never;

  const shirt: AliProduct = { ...dress, product_id: 42, product_title: "Linen Shirt" };

  it("searches every country and records where each product ships", async () => {
    const { db, created } = fakeDb();
    const stats = await importAliExpress(db, clientFor({ KE: [dress, shirt], DJ: [dress], SO: [], ET: [dress] }), {
      only: ["womenDresses"],
      now: () => now,
    });
    assert.deepEqual(created.get("ae_1005006123456789")?.shipsTo, ["KE", "DJ", "ET"]);
    assert.deepEqual(created.get("ae_42")?.shipsTo, ["KE"]);
    assert.equal(stats.added, 2);
    assert.deepEqual(stats.byCountry, { KE: 2, DJ: 1, SO: 0, ET: 1 });
  });

  it("only adds new countries to products already in the shop", async () => {
    const { db, created, updated } = fakeDb(["ae_1005006123456789"]);
    const stats = await importAliExpress(db, clientFor({ SO: [dress] }), {
      only: ["womenDresses"],
      now: () => now,
    });
    assert.equal(created.size, 0);
    assert.equal(stats.existing, 1);
    assert.ok(updated.get("ae_1005006123456789")?.shipsTo);
  });

  it("keeps going when one country's search fails", async () => {
    const { db } = fakeDb();
    const stats = await importAliExpress(db, clientFor({ KE: [dress] }), {
      only: ["womenDresses"],
      countries: ["XX", "KE"],
      now: () => now,
    });
    assert.deepEqual(stats.failed, ["womenDresses/XX"]);
    assert.equal(stats.added, 1);
  });
});
