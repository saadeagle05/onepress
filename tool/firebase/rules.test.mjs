// Tests for ../../firestore.rules. Needs the Firestore emulator:
//   npm run test:emulator        (from this folder)
// which starts the emulator, runs these tests and stops it again.

import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, test } from 'node:test';

import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  addDoc,
  collection,
  deleteDoc,
  doc,
  getCountFromServer,
  getDoc,
  getDocs,
  limit,
  orderBy,
  query,
  serverTimestamp,
  setDoc,
  updateDoc,
  where,
} from 'firebase/firestore';

const [host, port] = (process.env.FIRESTORE_EMULATOR_HOST ?? '127.0.0.1:8085').split(':');

let env;

/** The database as seen by a visitor who isn't signed in. */
const guest = () => env.unauthenticatedContext().firestore();
/** The database as seen by the signed-in shopper [uid]. */
const shopper = (uid, token = {}) => env.authenticatedContext(uid, token).firestore();

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-onepress',
    firestore: {
      host,
      port: Number(port),
      rules: readFileSync(new URL('../../firestore.rules', import.meta.url), 'utf8'),
    },
  });
});

after(() => env?.cleanup());

beforeEach(async () => {
  await env.clearFirestore();
  // Seed with rules off, the way the Admin SDK does.
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, 'products/p1'), {
      name: 'Dress',
      category: 'women',
      subcategory: 'womenDresses',
      gender: 'women',
      onSale: true,
      stores: ['shein', 'trendyol'],
      lowestPrice: 1158.99,
      rating: 4.5,
      reviewCount: 120,
    });
    await setDoc(doc(db, 'collections/c1'), { title: 'Denim', productIds: ['p1'], order: 1 });
    await setDoc(doc(db, 'users/alice'), { displayName: 'Alice' });
    await setDoc(doc(db, 'users/alice/saved/p1'), { savedAt: new Date() });
    await setDoc(doc(db, 'clicks/k1'), { productId: 'p1', source: 'product' });
  });
});

describe('catalogue', () => {
  test('anyone can read a product', async () => {
    await assertSucceeds(getDoc(doc(guest(), 'products/p1')));
    await assertSucceeds(getDoc(doc(shopper('alice'), 'products/p1')));
  });

  test('the product list query and its count() work for guests', async () => {
    const q = query(
      collection(guest(), 'products'),
      where('category', '==', 'women'),
      where('subcategory', '==', 'womenDresses'),
      where('gender', '==', 'women'),
      where('onSale', '==', true),
      where('stores', 'array-contains-any', ['shein']),
      orderBy('lowestPrice'),
      limit(21),
    );
    const page = await assertSucceeds(getDocs(q));
    if (page.size !== 1) throw new Error(`expected 1 product, got ${page.size}`);
    const count = await assertSucceeds(getCountFromServer(q));
    if (count.data().count !== 1) throw new Error('count() should be 1');
  });

  test('the whole catalogue and collections can be read', async () => {
    await assertSucceeds(getDocs(collection(guest(), 'products')));
    await assertSucceeds(getDocs(query(collection(guest(), 'collections'), orderBy('order'))));
  });

  test('visitors, shoppers and accounts without a role can’t change products or collections', async () => {
    for (const db of [guest(), shopper('alice'), shopper('boss', { admin: true })]) {
      await assertFails(setDoc(doc(db, 'products/p2'), { name: 'Fake' }));
      await assertFails(updateDoc(doc(db, 'products/p1'), { lowestPrice: 1 }));
      await assertFails(deleteDoc(doc(db, 'products/p1')));
      await assertFails(setDoc(doc(db, 'collections/c2'), { title: 'Fake' }));
      await assertFails(deleteDoc(doc(db, 'collections/c1')));
    }
  });
});

describe('shoppers’ own data', () => {
  test('a shopper can read and write their own profile', async () => {
    const db = shopper('alice');
    await assertSucceeds(getDoc(doc(db, 'users/alice')));
    await assertSucceeds(
      setDoc(doc(db, 'users/alice'), { displayName: 'Alice K', priceAlerts: true }, { merge: true }),
    );
  });

  test('a new shopper can create their profile', async () => {
    await assertSucceeds(
      setDoc(doc(shopper('bob'), 'users/bob'), { displayName: 'Bob', createdAt: serverTimestamp() }),
    );
  });

  test('nobody can read or change someone else’s profile', async () => {
    await assertFails(getDoc(doc(shopper('bob'), 'users/alice')));
    await assertFails(setDoc(doc(shopper('bob'), 'users/alice'), { displayName: 'Hacked' }));
    await assertFails(deleteDoc(doc(shopper('bob'), 'users/alice')));
    await assertFails(getDoc(doc(guest(), 'users/alice')));
  });

  test('nobody can list all users', async () => {
    await assertFails(getDocs(collection(shopper('alice'), 'users')));
  });

  test('profiles with the wrong kind of values are refused', async () => {
    const db = shopper('alice');
    await assertFails(setDoc(doc(db, 'users/alice'), { displayName: 'x'.repeat(101) }));
    await assertFails(setDoc(doc(db, 'users/alice'), { priceAlerts: 'yes' }));
  });

  test('saved items and outfits are private to their owner', async () => {
    const mine = shopper('alice');
    await assertSucceeds(getDocs(collection(mine, 'users/alice/saved')));
    await assertSucceeds(setDoc(doc(mine, 'users/alice/saved/p2'), { savedAt: serverTimestamp() }));
    await assertSucceeds(
      setDoc(doc(mine, 'users/alice/outfits/o1'), { name: 'Weekend', productIds: ['p1'] }),
    );
    await assertSucceeds(
      setDoc(doc(mine, 'users/alice/favorites/p1'), { addedAt: serverTimestamp() }),
    );
    await assertSucceeds(
      setDoc(doc(mine, 'users/alice/savedOutfits/o1'), { name: 'Work', productIds: ['p1'] }),
    );
    await assertSucceeds(deleteDoc(doc(mine, 'users/alice/saved/p1')));

    const theirs = shopper('bob');
    await assertFails(getDocs(collection(theirs, 'users/alice/saved')));
    await assertFails(setDoc(doc(theirs, 'users/alice/saved/p3'), { savedAt: serverTimestamp() }));
    await assertFails(getDocs(collection(guest(), 'users/alice/saved')));
  });

  test('only the known folders can be written under a profile', async () => {
    await assertFails(setDoc(doc(shopper('alice'), 'users/alice/anything/x'), { a: 1 }));
  });
});

describe('clicks', () => {
  test('guests and shoppers can record a click', async () => {
    await assertSucceeds(
      addDoc(collection(guest(), 'clicks'), {
        productId: 'p1',
        source: 'product',
        createdAt: serverTimestamp(),
      }),
    );
    await assertSucceeds(
      addDoc(collection(shopper('alice'), 'clicks'), {
        productId: 'p1',
        uid: 'alice',
        source: 'outfit',
        createdAt: serverTimestamp(),
      }),
    );
  });

  test('a click can’t pretend to be someone else or carry extra fields', async () => {
    await assertFails(
      addDoc(collection(shopper('bob'), 'clicks'), {
        productId: 'p1',
        uid: 'alice',
        source: 'product',
        createdAt: serverTimestamp(),
      }),
    );
    await assertFails(
      addDoc(collection(guest(), 'clicks'), {
        productId: 'p1',
        source: 'product',
        createdAt: serverTimestamp(),
        price: 0,
      }),
    );
    await assertFails(
      addDoc(collection(guest(), 'clicks'), { productId: 'p1', source: 'spam', createdAt: serverTimestamp() }),
    );
  });

  test('shoppers can’t read, change or delete clicks', async () => {
    await assertFails(getDoc(doc(shopper('alice'), 'clicks/k1')));
    await assertFails(getDocs(collection(guest(), 'clicks')));
    await assertFails(updateDoc(doc(shopper('alice'), 'clicks/k1'), { source: 'outfit' }));
    await assertFails(deleteDoc(doc(shopper('alice'), 'clicks/k1')));
  });
});

describe('everything else', () => {
  test('unknown collections are closed', async () => {
    await assertFails(getDoc(doc(shopper('alice'), 'secrets/x')));
    await assertFails(setDoc(doc(shopper('alice'), 'secrets/x'), { a: 1 }));
  });
});

// ── Admin panel ───────────────────────────────────────────────────────────

const HOUR = 3600 * 1000;
const mfa = { firebase: { sign_in_provider: 'password', sign_in_second_factor: 'totp' } };
/** The database as seen by an admin with [role] (and MFA unless [extra] says otherwise). */
const adminAs = (role, extra = mfa) => shopper(`${role}-uid`, { role, ...extra });
const stamp = (who, data) => ({ ...data, updatedBy: who });

describe('admin roles', () => {
  test('editors can add, change and delete products; their edits must be signed', async () => {
    const db = adminAs('editor', {});
    await assertSucceeds(
      setDoc(doc(db, 'products/p2'), stamp('editor-uid', { name: 'New', prices: {} })),
    );
    await assertSucceeds(updateDoc(doc(db, 'products/p1'), stamp('editor-uid', { name: 'Dress 2', prices: {} })));
    await assertFails(setDoc(doc(db, 'products/p3'), { name: 'No stamp', prices: {} }));
    await assertFails(setDoc(doc(db, 'products/p3'), stamp('someone-else', { name: 'x', prices: {} })));
    await assertSucceeds(deleteDoc(doc(db, 'products/p2')));
  });

  test('viewers and support can read but never change the catalogue', async () => {
    for (const role of ['viewer', 'support']) {
      const db = adminAs(role, {});
      await assertSucceeds(getDocs(collection(db, 'productDrafts')));
      await assertFails(setDoc(doc(db, 'products/p9'), stamp(`${role}-uid`, { name: 'x', prices: {} })));
      await assertFails(setDoc(doc(db, 'content/home'), stamp(`${role}-uid`, { a: 1 })));
      await assertFails(setDoc(doc(db, 'translations/tr'), stamp(`${role}-uid`, { strings: {} })));
    }
  });

  test('shoppers and visitors see no drafts and no admin data', async () => {
    for (const db of [guest(), shopper('alice'), shopper('boss', { admin: true })]) {
      await assertFails(getDocs(collection(db, 'productDrafts')));
      await assertFails(getDocs(collection(db, 'audit')));
      await assertFails(getDocs(collection(db, 'statsDaily')));
      await assertFails(getDocs(collection(db, 'supportMessages')));
      await assertFails(getDocs(collection(db, 'newsletter')));
      await assertFails(getDocs(collection(db, 'users')));
      await assertFails(getDoc(doc(db, 'settings/private')));
      await assertFails(setDoc(doc(db, 'settings/public'), { maintenance: { on: true } }));
      await assertFails(setDoc(doc(db, 'content/home'), { hacked: true }));
      await assertFails(setDoc(doc(db, 'admins/boss'), { role: 'owner' }));
    }
  });

  test('owners and managers must have used MFA (or be in their grace period)', async () => {
    await assertFails(getDocs(collection(adminAs('owner', {}), 'audit')));
    await assertFails(getDocs(collection(adminAs('manager', {}), 'audit')));
    await assertSucceeds(getDocs(collection(adminAs('owner'), 'audit')));
    await assertSucceeds(getDocs(collection(adminAs('owner', { mfaGraceUntil: Date.now() + HOUR }), 'audit')));
    await assertFails(getDocs(collection(adminAs('owner', { mfaGraceUntil: Date.now() - HOUR }), 'audit')));
  });

  test('a locked account gets no admin access', async () => {
    const locked = adminAs('editor', { lockedUntil: Date.now() + HOUR });
    await assertFails(getDocs(collection(locked, 'productDrafts')));
    await assertFails(setDoc(doc(locked, 'products/p5'), stamp('editor-uid', { name: 'x', prices: {} })));
    const expired = adminAs('editor', { lockedUntil: Date.now() - HOUR });
    await assertSucceeds(getDocs(collection(expired, 'productDrafts')));
  });

  test('settings: only owners write; managers are kept out', async () => {
    await assertSucceeds(getDoc(doc(guest(), 'settings/public')));
    await assertFails(setDoc(doc(adminAs('manager'), 'settings/public'), stamp('manager-uid', { a: 1 })));
    await assertSucceeds(setDoc(doc(adminAs('owner'), 'settings/public'), stamp('owner-uid', { a: 1 })));
    await assertFails(getDoc(doc(adminAs('manager'), 'settings/private')));
    await assertSucceeds(getDoc(doc(adminAs('owner'), 'settings/private')));
  });

  test('audit log: owners and managers read it; nobody writes it from the app', async () => {
    await assertSucceeds(getDocs(collection(adminAs('manager'), 'audit')));
    await assertFails(getDocs(collection(adminAs('editor', {}), 'audit')));
    await assertFails(addDoc(collection(adminAs('owner'), 'audit'), { action: 'fake' }));
  });

  test('users: support reads, nobody but the shopper writes', async () => {
    await assertSucceeds(getDoc(doc(adminAs('support', {}), 'users/alice')));
    await assertSucceeds(getDocs(collection(adminAs('support', {}), 'users')));
    await assertFails(getDoc(doc(adminAs('editor', {}), 'users/alice')));
    await assertFails(getDoc(doc(adminAs('viewer', {}), 'users/alice')));
    await assertFails(updateDoc(doc(adminAs('owner'), 'users/alice'), { displayName: 'X' }));
  });

  test('admins save their own preferences but never their role', async () => {
    const db = adminAs('editor', {});
    await assertSucceeds(setDoc(doc(db, 'admins/editor-uid'), { prefs: { theme: 'dark' } }));
    await assertFails(setDoc(doc(db, 'admins/editor-uid'), { role: 'owner' }, { merge: true }));
    await assertFails(setDoc(doc(db, 'admins/other'), { prefs: {} }));
  });
});

describe('shop analytics, contact and newsletter', () => {
  test('visitors add sessions, searches and contact messages; only the team reads them', async () => {
    const ref = doc(collection(guest(), 'sessions'));
    await assertSucceeds(
      setDoc(ref, { startedAt: serverTimestamp(), lastSeen: serverTimestamp(), device: 'phone', country: 'TR', lang: 'tr' }),
    );
    await assertSucceeds(updateDoc(ref, { lastSeen: serverTimestamp() }));
    await assertFails(updateDoc(ref, { country: 'US' }));
    await assertSucceeds(
      addDoc(collection(guest(), 'searches'), { q: 'dress', results: 0, lang: 'en', createdAt: serverTimestamp() }),
    );
    await assertSucceeds(
      addDoc(collection(guest(), 'supportMessages'), {
        email: 'a@b.co', message: 'Hello', status: 'new', createdAt: serverTimestamp(),
      }),
    );
    await assertFails(
      addDoc(collection(guest(), 'supportMessages'), {
        email: 'a@b.co', message: 'Hi', status: 'done', createdAt: serverTimestamp(),
      }),
    );
    await assertFails(getDocs(collection(guest(), 'sessions')));
    await assertSucceeds(getDocs(collection(adminAs('viewer', {}), 'sessions')));
    await assertSucceeds(getDocs(collection(adminAs('support', {}), 'supportMessages')));
    await assertFails(getDocs(collection(adminAs('editor', {}), 'supportMessages')));
  });

  test('a click can carry its store, country and device; admins read clicks', async () => {
    await assertSucceeds(
      addDoc(collection(guest(), 'clicks'), {
        productId: 'p1', source: 'product', store: 'shein', country: 'TR', device: 'phone',
        category: 'women', createdAt: serverTimestamp(),
      }),
    );
    await assertFails(
      addDoc(collection(guest(), 'clicks'), {
        productId: 'p1', source: 'product', store: 'ebay', createdAt: serverTimestamp(),
      }),
    );
    await assertSucceeds(getDocs(collection(adminAs('viewer', {}), 'clicks')));
  });

  test('newsletter sign-up is keyed by the address and records consent time', async () => {
    await assertSucceeds(
      setDoc(doc(guest(), 'newsletter/a@b.co'), {
        email: 'a@b.co', status: 'subscribed', consentAt: serverTimestamp(), lang: 'en',
      }),
    );
    await assertFails(
      setDoc(doc(guest(), 'newsletter/x@y.co'), {
        email: 'a@b.co', status: 'subscribed', consentAt: serverTimestamp(),
      }),
    );
    await assertFails(getDocs(collection(guest(), 'newsletter')));
    await assertSucceeds(getDocs(collection(adminAs('manager'), 'newsletter')));
    await assertFails(getDocs(collection(adminAs('editor', {}), 'newsletter')));
  });

  test('shoppers record their own sign-ins only', async () => {
    await assertSucceeds(
      addDoc(collection(shopper('alice'), 'loginHistory'), {
        uid: 'alice', kind: 'shop', device: 'computer', createdAt: serverTimestamp(),
      }),
    );
    await assertFails(
      addDoc(collection(shopper('alice'), 'loginHistory'), {
        uid: 'bob', kind: 'shop', device: 'computer', createdAt: serverTimestamp(),
      }),
    );
    await assertFails(
      addDoc(collection(shopper('alice'), 'loginHistory'), {
        uid: 'alice', kind: 'admin', device: 'computer', createdAt: serverTimestamp(),
      }),
    );
  });
});
