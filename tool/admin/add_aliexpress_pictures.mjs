// Gives each AliExpress product in the shop its other pictures, so its page
// shows the small pictures beside the main one (as AliExpress does).
//
// An AliExpress Portals export carries one picture per product. The rest are
// on the product's public AliExpress page, in its `imagePathList`. (Products
// imported through the API get theirs from the API; this is for the others.)
//
//   node add_aliexpress_pictures.mjs            (shows what it would do)
//   node add_aliexpress_pictures.mjs --write    (saves `images` on each product)
//   node add_aliexpress_pictures.mjs --write --all   (also redo products that have them)
//
// Needs a Firebase login that may write to the project, in
// GOOGLE_APPLICATION_CREDENTIALS. One page a second: be a polite visitor.

import { applicationDefault, initializeApp } from 'firebase-admin/app';
import { FieldValue, getFirestore } from 'firebase-admin/firestore';

const PROJECT_ID = process.env.FIREBASE_PROJECT_ID ?? 'onepress-1e688';
const MAX_PICTURES = 6;
const args = process.argv.slice(2);
const write = args.includes('--write');
const all = args.includes('--all');

/** Only pictures on AliExpress's own image servers. */
const PICTURE = /^https:\/\/[a-z0-9-]+\.(aliexpress-media\.com|alicdn\.com)\/kf\/[A-Za-z0-9_.-]+\.(jpg|jpeg|png|webp)$/;

/** The pictures on a product's AliExpress page, or a reason there are none. */
async function picturesOf(productId) {
  const res = await fetch(`https://www.aliexpress.com/item/${productId}.html`, {
    headers: {
      'User-Agent':
        'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0 Safari/537.36',
      'Accept-Language': 'en-US,en;q=0.9',
    },
    signal: AbortSignal.timeout(30000),
  });
  if (!res.ok) return { why: `page answered ${res.status}` };
  const html = await res.text();
  const m = html.match(/"imagePathList"\s*:\s*(\[[^\]]*\])/);
  if (!m) return { why: 'page has no picture list' };
  let list;
  try {
    list = JSON.parse(m[1]);
  } catch {
    return { why: 'picture list unreadable' };
  }
  const urls = [...new Set(list.filter((u) => typeof u === 'string' && PICTURE.test(u)))];
  return urls.length > 0 ? { urls } : { why: 'no usable pictures' };
}

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

initializeApp({ credential: applicationDefault(), projectId: PROJECT_ID });
const db = getFirestore();
const snap = await db.collection('products').where('stores', 'array-contains', 'aliexpress').get();

let done = 0, skipped = 0, failed = 0;
for (const doc of snap.docs) {
  const data = doc.data();
  const productId = data.prices?.aliexpress?.productId ?? doc.id.replace(/^ae_/, '');
  if (!/^\d+$/.test(String(productId))) { skipped++; continue; }
  if (!all && Array.isArray(data.images) && data.images.length > 1) { skipped++; continue; }

  let found;
  try {
    found = await picturesOf(productId);
  } catch (e) {
    found = { why: e.message };
  }
  if (!found.urls) {
    failed++;
    console.log(`  no pictures  ${doc.id}: ${found.why}`);
  } else {
    // The picture the shop already shows stays the main one.
    const main = typeof data.imageUrl === 'string' && data.imageUrl.startsWith('https://') ? data.imageUrl : found.urls[0];
    const images = [main, ...found.urls.filter((u) => u !== main)].slice(0, MAX_PICTURES);
    done++;
    console.log(`  ${String(images.length).padStart(2)} pictures  ${doc.id}  ${String(data.name).slice(0, 50)}`);
    if (write) await doc.ref.update({ images, updatedAt: FieldValue.serverTimestamp() });
  }
  await sleep(1000);
}
console.log(`${write ? 'Saved' : 'Would save'} pictures for ${done} products; ${skipped} already had them or were skipped; ${failed} without.`);
