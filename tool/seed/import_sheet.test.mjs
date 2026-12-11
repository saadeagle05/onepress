// npm test (in tool/seed)
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { importSheet, parsePrice, parseCsv, COLUMNS } from './import_sheet.mjs';

const NOW = '2026-12-04T10:00:00.000Z';
const header = COLUMNS.join(',');
const row = (cells) => COLUMNS.map((c) => cells[c] ?? '').map((v) => `"${v}"`).join(',');
const good = {
  name: 'Kadın Siyah Midi Elbise',
  brand: 'Example Brand',
  subcategory: 'women dresses',
  image_url: 'https://cdn.example.com/a.jpg',
  colors: 'Black #000000 | Ecru #edE3d1',
  sizes: 'S, M, L',
  details: 'Material: Cotton | Fit: Regular',
  trendyol_price: '1.299,90',
  trendyol_was_price: '1.599,90',
  trendyol_url: 'https://www.trendyol.com/x/y-p-123',
  shein_price: '1.350',
  shein_url: 'https://tr.shein.com/x-p-1.html',
  outfit_style: 'dress',
};

test('prices in Turkish and English formats', () => {
  assert.equal(parsePrice('1.234,50'), 1234.5);
  assert.equal(parsePrice('1234,50'), 1234.5);
  assert.equal(parsePrice('1,234.50'), 1234.5);
  assert.equal(parsePrice('1234.50'), 1234.5);
  assert.equal(parsePrice('₺1.299'), 1299);
  assert.equal(parsePrice('1299 TL'), 1299);
  assert.equal(parsePrice(''), null);
  assert.ok(Number.isNaN(parsePrice('abc')));
});

test('semicolon CSV with quotes and line breaks', () => {
  assert.deepEqual(parseCsv('a;b\n"x;1";"two\nlines ""q"""\n'), [['a', 'b'], ['x;1', 'two\nlines "q"']]);
});

test('a good row becomes an app product document', () => {
  const { products, problems } = importSheet(`${header}\n${row(good)}\n`, NOW);
  assert.deepEqual(problems, []);
  const [[id, p]] = Object.entries(products);
  assert.equal(id, 'example-brand-kadin-siyah-midi-elbise');
  assert.equal(p.category, 'women');
  assert.equal(p.subcategory, 'womenDresses');
  assert.equal(p.gender, 'women');
  assert.deepEqual(p.stores, ['trendyol', 'shein']);
  assert.equal(p.lowestStore, 'trendyol');
  assert.equal(p.lowestPrice, 1299.9);
  assert.equal(p.onSale, true);
  assert.equal(p.prices.trendyol.originalPrice, 1599.9);
  assert.equal(p.prices.shein.price, 1350);
  assert.deepEqual(p.sizes, ['S', 'M', 'L']);
  assert.deepEqual(p.colors[1], { name: 'Ecru', hex: '#EDE3D1' });
  assert.deepEqual(p.specs, { Material: 'Cotton', Fit: 'Regular' });
  assert.deepEqual(p.garment, { style: 'dress', colour: { name: 'Black', hex: '#000000' } });
  assert.deepEqual(p.createdAt, { __timestamp: NOW });
});

test('out of stock stores lose to in-stock ones', () => {
  const { products } = importSheet(
    `${header}\n${row({ ...good, trendyol_in_stock: 'no', trendyol_was_price: '' })}\n`, NOW);
  const p = Object.values(products)[0];
  assert.equal(p.lowestStore, 'shein');
  assert.equal(p.onSale, false);
});

test('problems are listed by row and nothing is accepted', () => {
  const bad = row({
    ...good,
    subcategory: 'socks',
    image_url: 'http://x.com/a.jpg',
    trendyol_url: 'https://www.amazon.com.tr/dp/B0',
    shein_price: 'cheap',
    trendyol_was_price: '10',
  });
  const { problems } = importSheet(`${header}\n${row(good)}\n${bad}\n${row(good)}\n`, NOW);
  const text = problems.join('\n');
  assert.match(text, /Row 3: subcategory "socks"/);
  assert.match(text, /Row 3: image_url must start with https/);
  assert.match(text, /Row 3: trendyol_url is a www\.amazon\.com\.tr link/);
  assert.match(text, /Row 3: shein_price "cheap"/);
  assert.match(text, /Row 3: trendyol_was_price "10" must be higher/);
  assert.match(text, /Row 4: id .* is the same as row 2/);
});

test('a row needs at least one store', () => {
  const { problems } = importSheet(
    `${header}\n${row({ ...good, trendyol_price: '', trendyol_was_price: '', trendyol_url: '', shein_price: '', shein_url: '' })}\n`, NOW);
  assert.match(problems.join('\n'), /no store price/);
});

test('unknown columns are reported', () => {
  const { problems } = importSheet('name,brand,subcategory,image_url,price\n', NOW);
  assert.match(problems[0], /Unknown column\(s\): price/);
});
