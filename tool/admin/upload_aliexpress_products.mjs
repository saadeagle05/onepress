// Uploads AliExpress products to the shop's database (Firestore `products`).
//
// The products come from an AliExpress Portals export (Ad Center → Select all
// → Export selected), turned into JSON by tool/aliexpress/export_to_json.py:
//
//   python3 ../aliexpress/export_to_json.py export.xls products.json
//   node upload_aliexpress_products.mjs products.json            (shows what it would do)
//   node upload_aliexpress_products.mjs products.json --write    (uploads)
//
// Needs a Firebase login that may write to the project, in
// GOOGLE_APPLICATION_CREDENTIALS. A product already in the shop keeps its
// name, group and anything an admin edited: only its AliExpress price, link
// and picture are refreshed.
//
// The document shape is lib/services/product_document.dart (and productDoc in
// functions/src/aliexpressImport.ts, which the API import uses for the same
// `ae_<id>` documents).

import { readFileSync } from 'node:fs';
import { applicationDefault, initializeApp } from 'firebase-admin/app';
import { FieldValue, getFirestore } from 'firebase-admin/firestore';

const PROJECT_ID = process.env.FIREBASE_PROJECT_ID ?? 'onepress-1e688';
/** Delivery countries of the East Africa shop (ShopCountry in lib/app/market.dart). */
const EAST_AFRICA = ['KE', 'DJ', 'SO', 'ET'];
/** The currency each shop shows (AppCurrency in lib/app/currency.dart). */
const SHOP_CURRENCY = { turkey: 'TRY', eastAfrica: 'USD' };

const [file, flag] = process.argv.slice(2);
if (!file) {
  console.error('Usage: node upload_aliexpress_products.mjs products.json [--write]');
  process.exit(2);
}
const write = flag === '--write';
const { products } = JSON.parse(readFileSync(file, 'utf8'));

/** The shop a product is for, from where its price ships to. */
const marketOf = (shipTo) => (EAST_AFRICA.includes(shipTo) ? 'eastAfrica' : shipTo === 'TR' ? 'turkey' : null);

/** The new document for [p], or a reason it can't be used. */
function documentFor(p, now) {
  const market = marketOf(p.shipTo);
  if (!market) return { why: `delivery country ${p.shipTo || '?'} is not one of the shops'` };
  if (p.currency !== SHOP_CURRENCY[market]) {
    return { why: `priced in ${p.currency}, but that shop shows ${SHOP_CURRENCY[market]}` };
  }
  const onSale = typeof p.originalPrice === 'number' && p.originalPrice > p.price;
  const entry = {
    price: p.price,
    currency: p.currency,
    url: p.url,
    inStock: true,
    updatedAt: now,
    productId: p.productId,
    shipTo: p.shipTo,
    ...(onSale ? { originalPrice: p.originalPrice } : {}),
  };
  return {
    entry,
    doc: {
      name: p.name,
      brand: 'AliExpress',
      category: p.category,
      subcategory: p.subcategory,
      gender: p.gender,
      imageUrl: p.imageUrl,
      colors: [],
      sizes: [],
      prices: { aliexpress: entry },
      stores: ['aliexpress'],
      lowestPrice: p.price,
      lowestStore: 'aliexpress',
      onSale,
      previousPrice: null,
      // Lists are ordered by these two, and Firestore leaves out a document
      // that lacks the field it orders by: so always written.
      rating: typeof p.rating === 'number' ? p.rating : 0,
      reviewCount: 0,
      trending: (p.sold ?? 0) >= 100,
      source: 'aliexpress-export',
      market,
      shipsTo: [p.shipTo],
      createdAt: now,
      updatedAt: now,
    },
  };
}

initializeApp({ credential: applicationDefault(), projectId: PROJECT_ID });
const db = getFirestore();
const now = new Date();
let added = 0, refreshed = 0, left = 0;

for (const p of products) {
  const made = documentFor(p, now);
  if (made.why) {
    left++;
    console.log(`  left out  ${p.id}: ${made.why}`);
    continue;
  }
  const ref = db.collection('products').doc(p.id);
  const old = await ref.get();
  if (!old.exists) {
    added++;
    console.log(`  add       ${p.id}  ${made.doc.market}  ${p.subcategory}  ${p.currency} ${p.price}  ${p.name.slice(0, 50)}`);
    if (write) await ref.set(made.doc);
    continue;
  }
  refreshed++;
  console.log(`  refresh   ${p.id}  ${p.currency} ${p.price}`);
  if (write) {
    await ref.update({
      'prices.aliexpress': made.entry,
      stores: FieldValue.arrayUnion('aliexpress'),
      shipsTo: FieldValue.arrayUnion(p.shipTo),
      imageUrl: p.imageUrl,
      lowestPrice: p.price,
      lowestStore: 'aliexpress',
      onSale: made.doc.onSale,
      updatedAt: now,
    });
  }
}

console.log(`${write ? 'Uploaded' : 'Would upload'}: ${added} new, ${refreshed} refreshed, ${left} left out.`);
if (!write) console.log('Nothing was written. Add --write to upload.');
