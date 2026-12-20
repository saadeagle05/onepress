// Turns your product spreadsheet (saved as CSV) into tool/seed/products.json,
// the file seed.mjs uploads. It checks every row first: if any row has a
// problem it lists them all (with the row number) and writes nothing.
//
//   cd tool/seed && npm run import                 (reads products.csv)
//   cd tool/seed && node import_sheet.mjs my.csv   (reads another file)
//
// Columns and examples: docs/adding-products.md. Template: products-template.csv.
// Commas, semicolons (Turkish Excel) and tabs all work as separators.

import { readFileSync, writeFileSync, existsSync } from 'node:fs';

// --- What the app accepts (keep in step with lib/data/models/*.dart) -------

/** Store keys in the app's order (Store.values). */
const STORES = ['amazon', 'trendyol', 'shein'];
const STORE_HOSTS = {
  amazon: [/(^|\.)amazon\.com\.tr$/, /^amzn\.(to|eu)$/],
  trendyol: [/(^|\.)trendyol\.com$/, /^ty\.gl$/],
  shein: [/(^|\.)shein\.com(\.tr)?$/],
};

/** Subcategory.name → [section, url slug] (lib/data/models/product.dart). */
const SUBCATEGORIES = {
  womenDresses: ['women', 'dresses'],
  womenJeans: ['women', 'jeans'],
  womenActivewear: ['women', 'activewear'],
  womenHandbags: ['women', 'handbags'],
  womenShoes: ['women', 'shoes'],
  womenCoats: ['women', 'coats-jackets'],
  womenSwimwear: ['women', 'swimwear'],
  womenBeauty: ['women', 'beauty'],
  womenClothing: ['women', 'clothing'],
  womenAccessories: ['women', 'jewelry-accessories'],
  menJeans: ['men', 'jeans'],
  menShirts: ['men', 'shirts-tees'],
  menOvershirts: ['men', 'overshirts'],
  menSportswear: ['men', 'sportswear'],
  menShoes: ['men', 'shoes'],
  menWatches: ['men', 'watches'],
  menAccessories: ['men', 'wallets-accessories'],
  menGrooming: ['men', 'grooming'],
  menCoats: ['men', 'coats-jackets'],
  menClothing: ['men', 'clothing'],
  techAudio: ['tech', 'earbuds-headphones'],
  techSmartwatches: ['tech', 'smartwatches'],
  techPhoneAccessories: ['tech', 'phone-accessories'],
  techChargers: ['tech', 'chargers-power-banks'],
  techSpeakers: ['tech', 'speakers'],
  techGadgets: ['tech', 'projectors-gadgets'],
  homeLamps: ['home', 'lamps'],
  homeBedding: ['home', 'bedding'],
  homeKitchen: ['home', 'kitchen'],
  homeStorage: ['home', 'storage'],
  homeDecor: ['home', 'decor-candles'],
  homeOutdoor: ['home', 'outdoor-sports'],
};
const GENDERS = ['women', 'men', 'unisex'];
/** GarmentStyle.name (lib/data/models/garment.dart). */
const OUTFIT_STYLES = [
  'shirt', 'tee', 'knit', 'dress', 'robe',
  'trousers', 'skirt', 'shorts', 'sneakers', 'boots',
];

export const COLUMNS = [
  'id', 'name', 'brand', 'subcategory', 'gender', 'image_url',
  'description', 'highlights', 'details', 'colors', 'sizes',
  'rating', 'review_count', 'trending',
  ...STORES.flatMap((s) => [`${s}_price`, `${s}_was_price`, `${s}_url`, `${s}_in_stock`]),
  'outfit_style', 'outfit_color',
];
const REQUIRED = ['name', 'brand', 'subcategory', 'image_url'];

// --- CSV --------------------------------------------------------------------

/** Rows of cells. Handles quotes, "" inside quotes, and line breaks in cells. */
export function parseCsv(text) {
  text = text.replace(/^﻿/, '');
  const firstLine = text.split(/\r?\n/, 1)[0];
  const count = (ch) => firstLine.split(ch).length - 1;
  const sep = [',', ';', '\t'].reduce((a, b) => (count(b) > count(a) ? b : a));

  const rows = [];
  let row = [];
  let cell = '';
  let quoted = false;
  for (let i = 0; i < text.length; i++) {
    const ch = text[i];
    if (quoted) {
      if (ch === '"' && text[i + 1] === '"') { cell += '"'; i++; }
      else if (ch === '"') quoted = false;
      else cell += ch;
    } else if (ch === '"' && cell === '') quoted = true;
    else if (ch === sep) { row.push(cell); cell = ''; }
    else if (ch === '\n' || ch === '\r') {
      if (ch === '\r' && text[i + 1] === '\n') i++;
      row.push(cell); rows.push(row); row = []; cell = '';
    } else cell += ch;
  }
  if (cell !== '' || row.length) { row.push(cell); rows.push(row); }
  return rows;
}

// --- Cell readers -----------------------------------------------------------

/** "1.234,50", "1234,50", "1,234.50", "1234.50", "₺1.299", "1299 TL" → number. */
export function parsePrice(raw) {
  let s = raw.replace(/[₺\s]|TL|TRY/gi, '');
  if (s === '') return null;
  if (!/^[\d.,]+$/.test(s)) return NaN;
  const lastDot = s.lastIndexOf('.');
  const lastComma = s.lastIndexOf(',');
  if (lastDot >= 0 && lastComma >= 0) {
    const dec = lastDot > lastComma ? '.' : ',';
    const thousands = dec === '.' ? ',' : '.';
    s = s.split(thousands).join('').replace(dec, '.');
  } else if (lastComma >= 0) {
    // Turkish decimal comma, unless it is clearly 1,234,567 thousands.
    s = /^\d{1,3}(,\d{3}){2,}$/.test(s) ? s.split(',').join('') : s.replace(',', '.');
  } else if (lastDot >= 0 && /^\d{1,3}(\.\d{3})+$/.test(s)) {
    s = s.split('.').join(''); // Turkish thousands: 1.299 lira
  }
  return Number(s);
}

const YES = ['yes', 'y', 'true', '1', 'evet', 'x'];
const NO = ['no', 'n', 'false', '0', 'hayır', 'hayir'];

const fold = (s) =>
  s.toLocaleLowerCase('tr')
    .replace(/[çćč]/g, 'c').replace(/ğ/g, 'g').replace(/[ıì]/g, 'i')
    .replace(/[öô]/g, 'o').replace(/[şś]/g, 's').replace(/[üû]/g, 'u')
    .normalize('NFKD').replace(/[̀-ͯ]/g, '');

/** "womenDresses", "women dresses", "Women / Dresses", "women-dresses" → womenDresses. */
function matchSubcategory(raw) {
  const key = fold(raw).replace(/[^a-z]/g, '');
  for (const [name, [section, slug]] of Object.entries(SUBCATEGORIES)) {
    if (key === name.toLowerCase() || key === section + slug.replace(/-/g, '')) return name;
  }
  return null;
}

const slugify = (s) => fold(s).replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '').slice(0, 80);
const list = (raw) => raw.split(/\s*[|\n]\s*/).map((s) => s.trim()).filter(Boolean);

// --- One row → one product --------------------------------------------------

function readRow(get, rowNo, problems, now) {
  const bad = (msg) => problems.push(`Row ${rowNo}: ${msg}`);

  for (const col of REQUIRED) if (!get(col)) bad(`"${col}" is empty.`);

  const subcategory = get('subcategory') ? matchSubcategory(get('subcategory')) : null;
  if (get('subcategory') && !subcategory) {
    bad(`subcategory "${get('subcategory')}" is not one of the app's (see docs/adding-products.md).`);
  }
  const section = subcategory ? SUBCATEGORIES[subcategory][0] : null;

  let gender = fold(get('gender'));
  if (gender === 'woman' || gender === 'kadin') gender = 'women';
  if (gender === 'man' || gender === 'erkek') gender = 'men';
  if (!gender) gender = section === 'women' || section === 'men' ? section : 'unisex';
  else if (!GENDERS.includes(gender)) bad(`gender "${get('gender')}" must be women, men or unisex.`);

  const imageUrl = get('image_url');
  if (imageUrl && !/^https:\/\/\S+$/.test(imageUrl)) bad('image_url must start with https://');

  const colors = [];
  for (const c of list(get('colors'))) {
    const m = c.match(/^(.*?)\s*(#[0-9a-f]{6})$/i);
    if (!m || !m[1]) bad(`color "${c}" must look like "Black #000000".`);
    else colors.push({ name: m[1], hex: m[2].toUpperCase() });
  }

  const specs = {};
  for (const d of list(get('details'))) {
    const i = d.indexOf(':');
    if (i <= 0) bad(`detail "${d}" must look like "Material: Cotton".`);
    else specs[d.slice(0, i).trim()] = d.slice(i + 1).trim();
  }

  let rating = 0;
  if (get('rating')) {
    rating = parsePrice(get('rating'));
    if (!(rating >= 0 && rating <= 5)) bad(`rating "${get('rating')}" must be a number from 0 to 5.`);
  }
  let reviewCount = 0;
  if (get('review_count')) {
    reviewCount = Number(get('review_count').replace(/[.,\s]/g, ''));
    if (!Number.isInteger(reviewCount) || reviewCount < 0) bad('review_count must be a whole number.');
  }
  const yesNo = (col, fallback) => {
    const v = fold(get(col));
    if (!v) return fallback;
    if (YES.includes(v)) return true;
    if (NO.includes(v)) return false;
    bad(`${col} "${get(col)}" must be yes or no.`);
    return fallback;
  };
  const trending = yesNo('trending', false);

  // Prices: a store counts when its price or link is filled in.
  const prices = {};
  for (const store of STORES) {
    const priceRaw = get(`${store}_price`);
    const url = get(`${store}_url`);
    const wasRaw = get(`${store}_was_price`);
    if (!priceRaw && !url && !wasRaw) continue;
    const price = parsePrice(priceRaw);
    if (!(price > 0)) { bad(`${store}_price "${priceRaw}" is missing or not a price.`); continue; }
    let host = null;
    try { host = new URL(url).hostname.toLowerCase(); } catch { /* checked below */ }
    if (!url) bad(`${store}_url is empty (the price needs the product's link).`);
    else if (!url.startsWith('https://') || !host) bad(`${store}_url must start with https://`);
    else if (!STORE_HOSTS[store].some((re) => re.test(host))) {
      bad(`${store}_url is a ${host} link, not a ${store} one.`);
    }
    const entry = {
      price,
      currency: 'TRY',
      url,
      inStock: yesNo(`${store}_in_stock`, true),
      updatedAt: { __timestamp: now },
    };
    if (wasRaw) {
      const was = parsePrice(wasRaw);
      if (!(was > price)) bad(`${store}_was_price "${wasRaw}" must be higher than the price.`);
      else entry.originalPrice = was;
    }
    prices[store] = entry;
  }
  const stores = STORES.filter((s) => prices[s]);
  if (stores.length === 0) bad('no store price: fill in at least one store\'s price and link.');

  // Same rule as Product.bestOffer and functions/src/pricing.ts.
  const inStock = stores.filter((s) => prices[s].inStock);
  const pool = inStock.length ? inStock : stores;
  const lowestStore = pool.reduce((a, b) => (prices[b].price < prices[a].price ? b : a), pool[0]);

  let garment = null;
  const style = fold(get('outfit_style'));
  if (style) {
    if (!OUTFIT_STYLES.includes(style)) {
      bad(`outfit_style "${get('outfit_style')}" must be one of: ${OUTFIT_STYLES.join(', ')}.`);
    } else {
      let colour = colors[0] ?? null;
      if (get('outfit_color')) {
        const m = get('outfit_color').match(/^(.*?)\s*(#[0-9a-f]{6})$/i);
        if (!m || !m[1]) bad(`outfit_color "${get('outfit_color')}" must look like "Black #000000".`);
        else colour = { name: m[1], hex: m[2].toUpperCase() };
      }
      if (!colour) bad('outfit_style needs a colour: fill in colors or outfit_color.');
      else garment = { style, colour };
    }
  }

  return {
    id: get('id') || slugify(`${get('brand')} ${get('name')}`),
    doc: {
      name: get('name'),
      brand: get('brand'),
      category: section,
      subcategory,
      gender,
      imageUrl,
      colors,
      sizes: list(get('sizes').replace(/,(?!\d)/g, '|')),
      prices,
      stores,
      lowestPrice: lowestStore ? prices[lowestStore].price : null,
      lowestStore: lowestStore ?? null,
      onSale: Boolean(lowestStore && prices[lowestStore].originalPrice),
      description: get('description'),
      highlights: list(get('highlights')),
      specs,
      rating,
      reviewCount,
      trending,
      dealEndsAt: null,
      previousPrice: null,
      garment,
      layer: null,
      layerImage: {},
      createdAt: { __timestamp: now },
      updatedAt: { __timestamp: now },
    },
  };
}

// --- Whole sheet ------------------------------------------------------------

export function importSheet(text, now = new Date().toISOString()) {
  const rows = parseCsv(text);
  const problems = [];
  const header = (rows.shift() ?? []).map((h) => fold(h).trim().replace(/[\s-]+/g, '_'));
  const unknown = header.filter((h) => h && !COLUMNS.includes(h));
  if (unknown.length) problems.push(`Unknown column(s): ${unknown.join(', ')}. Use the names in products-template.csv.`);
  for (const col of REQUIRED) {
    if (!header.includes(col)) problems.push(`The "${col}" column is missing.`);
  }
  if (problems.length) return { products: {}, problems };

  const products = {};
  const seen = new Map();
  rows.forEach((cells, i) => {
    const rowNo = i + 2; // as the spreadsheet numbers it (row 1 is the header)
    if (cells.every((c) => c.trim() === '')) return;
    const get = (col) => {
      const at = header.indexOf(col);
      return at < 0 ? '' : (cells[at] ?? '').trim();
    };
    const { id, doc } = readRow(get, rowNo, problems, now);
    if (!/^[A-Za-z0-9_-]{1,100}$/.test(id)) {
      problems.push(`Row ${rowNo}: id "${id}" may only use letters, digits, - and _.`);
    } else if (seen.has(id)) {
      problems.push(`Row ${rowNo}: id "${id}" is the same as row ${seen.get(id)}. Give one of them its own id.`);
    } else {
      seen.set(id, rowNo);
      products[id] = doc;
    }
  });
  if (!Object.keys(products).length && !problems.length) problems.push('The sheet has no products.');
  return { products, problems };
}

// --- Command line -----------------------------------------------------------

if (import.meta.url === `file://${process.argv[1]}`) {
  const input = new URL(process.argv[2] ?? './products.csv', `file://${process.cwd()}/`);
  if (!existsSync(input)) {
    console.error(`Can't find ${input.pathname}.\nSave your spreadsheet as CSV there (start from products-template.csv).`);
    process.exit(1);
  }
  const { products, problems } = importSheet(readFileSync(input, 'utf8'));
  if (problems.length) {
    console.error(`Nothing was written. Fix these ${problems.length} problem(s) in the sheet and run it again:\n`);
    for (const p of problems) console.error(`  • ${p}`);
    process.exit(1);
  }
  const out = new URL('./products.json', import.meta.url);
  writeFileSync(out, JSON.stringify({ products }, null, 2) + '\n');
  const ids = Object.keys(products);
  console.log(`OK: ${ids.length} product(s) checked and written to tool/seed/products.json.`);
  console.log('Next: npm run seed:emulator to try them, or npm run seed:production to go live.');
}
