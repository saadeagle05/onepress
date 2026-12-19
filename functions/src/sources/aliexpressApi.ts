import { createHmac } from "node:crypto";

/**
 * A small client for the AliExpress Open Platform affiliate API
 * (AliExpress Portals). Official API only: no scraping.
 *
 * Every call goes to one gateway with the method name as a parameter. A
 * call is signed with the app secret: sort all parameters by name, join
 * them as name+value with nothing in between, HMAC-SHA256 that string with
 * the secret, and send the upper-case hex digest as `sign`.
 *
 * Docs: https://openservice.aliexpress.com (Affiliate API).
 */

export const ALIEXPRESS_GATEWAY = "https://api-sg.aliexpress.com/sync";

export interface AliExpressKeys {
  appKey: string;
  appSecret: string;
  /** The Portals tracking id: it puts the commission on OnePress's account. */
  trackingId: string;
}

/** Whether [keys] look real (not empty or a deploy placeholder). */
export function hasKeys(keys: AliExpressKeys): boolean {
  const real = (v: string) => v.trim() !== "" && !/^(placeholder|todo|none|x+)$/i.test(v.trim());
  return real(keys.appKey) && real(keys.appSecret) && real(keys.trackingId);
}

/** The `sign` for [params] (which must not contain `sign` itself). */
export function sign(params: Record<string, string>, secret: string): string {
  const text = Object.keys(params)
    .sort()
    .map((k) => `${k}${params[k]}`)
    .join("");
  return createHmac("sha256", secret).update(text, "utf8").digest("hex").toUpperCase();
}

/** One product as the affiliate API returns it (only the fields we use). */
export interface AliProduct {
  product_id: number | string;
  product_title?: string;
  product_main_image_url?: string;
  product_small_image_urls?: { string?: string[] };
  target_sale_price?: string;
  target_original_price?: string;
  target_sale_price_currency?: string;
  discount?: string;
  /** Positive feedback, like "96.5%". */
  evaluate_rate?: string;
  /** Orders in the last 30 days. */
  lastest_volume?: number;
  /** Affiliate link: buying through it earns the commission. */
  promotion_link?: string;
  product_detail_url?: string;
  first_level_category_name?: string;
  second_level_category_name?: string;
  shop_name?: string;
}

export class AliExpressError extends Error {
  constructor(
    message: string,
    readonly code?: string,
  ) {
    super(message);
    this.name = "AliExpressError";
  }
}

type Fetch = (url: string, init: { method: string; headers: Record<string, string>; body: string }) => Promise<{
  ok: boolean;
  status: number;
  json(): Promise<unknown>;
}>;

export interface ClientOptions {
  /** For tests: replaces the network call. */
  fetch?: Fetch;
  now?: () => number;
}

export class AliExpressClient {
  private readonly fetch: Fetch;
  private readonly now: () => number;

  constructor(
    private readonly keys: AliExpressKeys,
    { fetch: f, now = Date.now }: ClientOptions = {},
  ) {
    this.fetch = f ?? (globalThis.fetch as unknown as Fetch);
    this.now = now;
  }

  /** Calls [method] with [params] and returns the decoded response body. */
  async call(method: string, params: Record<string, string>): Promise<Record<string, unknown>> {
    const all: Record<string, string> = {
      ...params,
      method,
      app_key: this.keys.appKey,
      sign_method: "sha256",
      timestamp: String(this.now()),
    };
    all.sign = sign(all, this.keys.appSecret);
    const res = await this.fetch(ALIEXPRESS_GATEWAY, {
      method: "POST",
      headers: { "Content-Type": "application/x-www-form-urlencoded;charset=utf-8" },
      body: new URLSearchParams(all).toString(),
    });
    if (!res.ok) throw new AliExpressError(`AliExpress HTTP ${res.status}`);
    const body = (await res.json()) as Record<string, unknown>;
    const error = body.error_response as { code?: string; msg?: string } | undefined;
    if (error) throw new AliExpressError(`AliExpress: ${error.msg ?? "error"}`, error.code);
    return body;
  }

  /**
   * Products for [keywords] that ship to [shipTo], best sellers first,
   * priced in [currency]. One page (at most 50).
   */
  async searchProducts(opts: {
    keywords: string;
    shipTo: string;
    currency: string;
    language?: string;
    page?: number;
    pageSize?: number;
  }): Promise<AliProduct[]> {
    const body = await this.call("aliexpress.affiliate.product.query", {
      keywords: opts.keywords,
      ship_to_country: opts.shipTo,
      target_currency: opts.currency,
      target_language: opts.language ?? "EN",
      tracking_id: this.keys.trackingId,
      sort: "LAST_VOLUME_DESC",
      page_no: String(opts.page ?? 1),
      page_size: String(Math.min(opts.pageSize ?? 20, 50)),
    });
    return productsIn(body, "aliexpress_affiliate_product_query_response");
  }

  /** Current details of up to 20 products, by AliExpress product id. */
  async productDetails(opts: {
    ids: string[];
    shipTo: string;
    currency: string;
    language?: string;
  }): Promise<AliProduct[]> {
    if (opts.ids.length === 0) return [];
    const body = await this.call("aliexpress.affiliate.productdetail.get", {
      product_ids: opts.ids.slice(0, 20).join(","),
      country: opts.shipTo,
      target_currency: opts.currency,
      target_language: opts.language ?? "EN",
      tracking_id: this.keys.trackingId,
    });
    return productsIn(body, "aliexpress_affiliate_productdetail_get_response");
  }
}

/** The product list inside a response, or [] when there are none. */
export function productsIn(body: Record<string, unknown>, key: string): AliProduct[] {
  const resp = (body[key] as { resp_result?: Record<string, unknown> } | undefined)?.resp_result;
  if (!resp) throw new AliExpressError("AliExpress: unexpected response");
  const code = Number(resp.resp_code);
  // 405: "no products found"; anything else but 200 is an error.
  if (code === 405) return [];
  if (code !== 200) throw new AliExpressError(`AliExpress: ${String(resp.resp_msg ?? code)}`, String(code));
  const result = resp.result as { products?: { product?: AliProduct[] } } | undefined;
  return result?.products?.product ?? [];
}

/** "12.34" → 12.34; anything unusable → null. */
export function money(v: unknown): number | null {
  const n = typeof v === "number" ? v : Number.parseFloat(String(v ?? ""));
  return Number.isFinite(n) && n > 0 ? Math.round(n * 100) / 100 : null;
}
