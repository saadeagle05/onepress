import { FieldValue } from "firebase-admin/firestore";
import { onDocumentWritten } from "firebase-functions/v2/firestore";

import { STORES } from "../pricing.js";
import { db } from "./common.js";

/**
 * Keeps each product's price history (`products/{id}/priceHistory`): one
 * entry whenever any store's price or stock changes, from the sync or an
 * admin edit. The product page chart in the admin reads it.
 */
export const recordPriceHistory = onDocumentWritten(
  { document: "products/{productId}", region: "europe-west1" },
  async (event) => {
    const after = event.data?.after.exists ? event.data.after.data() : undefined;
    if (!after) return;
    const before = event.data?.before.exists ? event.data.before.data() : undefined;
    const prices: Record<string, { price: number; inStock: boolean }> = {};
    let changed = !before;
    for (const s of STORES) {
      const a = after.prices?.[s];
      if (!a || typeof a.price !== "number") continue;
      prices[s] = { price: a.price, inStock: a.inStock !== false };
      const b = before?.prices?.[s];
      if (!b || b.price !== a.price || (b.inStock !== false) !== (a.inStock !== false)) changed = true;
    }
    if (before) {
      for (const s of STORES) if (before.prices?.[s] && !after.prices?.[s]) changed = true;
    }
    if (!changed || Object.keys(prices).length === 0) return;
    await db()
      .collection("products")
      .doc(event.params.productId)
      .collection("priceHistory")
      .add({ prices, lowestPrice: after.lowestPrice ?? null, at: FieldValue.serverTimestamp() });
  },
);
