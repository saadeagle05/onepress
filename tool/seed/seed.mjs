// Uploads tool/seed/products.json (your products, one entry per document id,
// in the format described in lib/services/product_document.dart; made from
// your spreadsheet by import_sheet.mjs, see docs/adding-products.md) to the
// `products` collection, and its optional "collections" (home-page sets)
// to `collections`. Safe to run again: each product is overwritten,
// but keeps its original createdAt.
//
// Emulator (default, nothing leaves your computer):
//   firebase emulators:start --only firestore      (in another terminal)
//   cd tool/seed && npm install && npm run seed:emulator
//
// The real database (onepress-1e688): needs admin credentials, because the
// security rules don't let the app write products. Either
//   gcloud auth application-default login
// or download a service-account key (Firebase console > Project settings >
// Service accounts) to tool/seed/keys/ (git-ignored, never commit it) and
//   export GOOGLE_APPLICATION_CREDENTIALS=tool/seed/keys/<file>.json
// then
//   cd tool/seed && npm run seed:production

import { readFileSync } from 'node:fs';
import { initializeApp, applicationDefault } from 'firebase-admin/app';
import { getFirestore, Timestamp } from 'firebase-admin/firestore';

const PROJECT_ID = 'onepress-1e688';
const emulator = process.env.FIRESTORE_EMULATOR_HOST;
const production = process.argv.includes('--production');

if (!emulator && !production) {
  console.error(
    'Refusing to run: set FIRESTORE_EMULATOR_HOST for the emulator, or pass ' +
      '--production to write to the real database.',
  );
  process.exit(1);
}
if (emulator && production) {
  console.error('Pick one: FIRESTORE_EMULATOR_HOST is set and --production was passed.');
  process.exit(1);
}

initializeApp(
  emulator ? { projectId: PROJECT_ID } : { projectId: PROJECT_ID, credential: applicationDefault() },
);
const db = getFirestore();

/** {"__timestamp": iso} → Firestore Timestamp, everywhere in the tree. */
function revive(value) {
  if (Array.isArray(value)) return value.map(revive);
  if (value && typeof value === 'object') {
    if (typeof value.__timestamp === 'string') {
      return Timestamp.fromDate(new Date(value.__timestamp));
    }
    return Object.fromEntries(Object.entries(value).map(([k, v]) => [k, revive(v)]));
  }
  return value;
}

// --file other.json uploads another file. The made-up test catalogue
// (mock-products.json) may only go to the emulator.
const fileArg = process.argv.indexOf('--file');
const fileName = fileArg > 0 ? process.argv[fileArg + 1] : 'products.json';
if (production && /mock/i.test(fileName)) {
  console.error(`Refusing to upload ${fileName} to the real database: it is made-up test data.`);
  process.exit(1);
}
const file = new URL(`./${fileName}`, import.meta.url);
const { products, collections = {} } = JSON.parse(readFileSync(file, 'utf8'));
const ids = Object.keys(products);
console.log(
  `Uploading ${ids.length} products to ${emulator ? `the emulator (${emulator})` : `${PROJECT_ID} (PRODUCTION)`}…`,
);

const collection = db.collection('products');
const BATCH = 400; // Firestore allows 500 writes per batch.
for (let i = 0; i < ids.length; i += BATCH) {
  const chunk = ids.slice(i, i + BATCH);
  const refs = chunk.map((id) => collection.doc(id));
  const existing = await db.getAll(...refs);
  const batch = db.batch();
  existing.forEach((snap, j) => {
    const data = revive(products[chunk[j]]);
    const createdAt = snap.exists ? snap.get('createdAt') : undefined;
    if (createdAt) data.createdAt = createdAt;
    batch.set(refs[j], data);
  });
  await batch.commit();
  console.log(`  ${Math.min(i + BATCH, ids.length)} / ${ids.length}`);
}
const collectionIds = Object.keys(collections);
if (collectionIds.length) {
  console.log(`Uploading ${collectionIds.length} collections…`);
  const batch = db.batch();
  for (const id of collectionIds) {
    batch.set(db.collection('collections').doc(id), collections[id]);
  }
  await batch.commit();
}
console.log('Done.');
