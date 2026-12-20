<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/brand/logo-on-dark.png">
    <img src="docs/brand/logo-on-light.png" alt="OnePress" width="320">
  </picture>
</p>

<h3 align="center">Shopping in one press</h3>

<p align="center">
  Search Amazon.com.tr, Trendyol and Shein in one place, compare prices,<br>
  and build a whole outfit on a model before you buy.
</p>

<p align="center">
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-3-02569B?logo=flutter&logoColor=white">
  <img alt="Dart" src="https://img.shields.io/badge/Dart-3-0175C2?logo=dart&logoColor=white">
  <img alt="Firebase" src="https://img.shields.io/badge/Firebase-Firestore%20%7C%20Auth%20%7C%20Functions-FFCA28?logo=firebase&logoColor=black">
  <img alt="Platforms" src="https://img.shields.io/badge/platforms-Web%20%7C%20Android%20%7C%20iOS-555">
  <img alt="Languages" src="https://img.shields.io/badge/languages-EN%20%7C%20TR%20%7C%20AR%20%7C%20FR%20%7C%20SO-555">
</p>

<p align="center">
  <img src="docs/screenshots/model-2026-12-04/01-home-desktop.png" alt="OnePress home page" width="760">
</p>

<p align="center">
  <img src="docs/screenshots/model-2026-12-04/04-woman-look1-phone.png" alt="Outfit Builder on a phone" width="220">
  &nbsp;
  <img src="docs/screenshots/model-2026-12-04/11-dark-phone.png" alt="Dark mode" width="220">
  &nbsp;
  <img src="docs/screenshots/model-2026-12-04/14-arabic-home-phone.png" alt="Arabic, right to left" width="220">
</p>

## Contents

- [Features](#features)
- [Tech stack](#tech-stack)
- [Project structure](#project-structure)
- [Getting started](#getting-started)
- [Build for the web](#build-for-the-web)
- [Not done yet](#not-done-yet)
- [Admin guide](#admin-guide)
- [License](#license)

## Features

- **One search, three stores:** Amazon.com.tr, Trendyol and Shein, with filters
- **Home** with category filters, trending items and deals
- **Product pages** and side-by-side **compare**
- **Outfit Builder:** dress a model, pick skin tone and figure, save looks, then buy every piece from the store that has it cheapest
- **Saved items and looks**, account settings, light and dark mode
- **Five languages:** English, Turkish, Arabic, French and Somali, with a right-to-left layout for Arabic
- **Admin panel** at `/admin` with roles, two-step verification and an audit log
- Everything the shopper saves is kept on the device between visits

## Tech stack

| Area | Tools |
|---|---|
| App | Flutter, Dart, Riverpod (state), go_router (navigation) |
| Backend | Firebase: Firestore, Authentication, Storage, Hosting |
| Server code | Cloud Functions in TypeScript (price updates, admin tasks, backups) |
| Security | Firestore and Storage rules, tested with the Firebase emulator |
| Tests | `flutter test` (widget, accessibility and contrast tests) |

## Project structure

```
lib/
  app/        theme, router, currency, site settings
  features/   shop screens: home, search, product, compare, outfit, saved, account…
  admin/      the admin panel (loads only at /admin)
  data/       models
  services/   Firestore, auth and product services
  l10n/       translations (5 languages)
functions/    Cloud Functions (TypeScript)
test/         Flutter tests
tool/         scripts: seeding, translations, admin set-up, local servers
docs/         guides, brand files and screenshots
```

## Getting started

You need the [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart 3.13 or later).

```sh
flutter pub get
flutter run -d chrome
flutter test
```

## Build for the web

```sh
flutter build web --dart-define=CONTACT_EMAIL=you@yourdomain.com
```

The site is in `build/web`. Icon tree-shaking is on by default in release
builds. The Outfit Builder, Compare, Login, the info pages and the design
gallery download on first use (`deferred as` imports in
`lib/app/router.dart`), so the first download stays smaller.

### Two shops on one address

onepressapp.com shows the East Africa shop to visitors in Africa and the
Türkiye shop to everyone else. Build both and publish them together:

```sh
sh tool/build_web_markets.sh
firebase deploy --only hosting
```

The script builds the Türkiye shop into `build/web`, builds the East Africa
shop (`--dart-define=MARKET=eastAfrica`) beside it, and copies the East
Africa program files into `build/web/by-country/ALL_<country>/` for every
African country. `firebase.json` names that folder as Hosting's `i18n` root,
so Firebase picks the files by the visitor's country (from their IP address).
The list of countries is at the top of the script.

A plain `flutter build web` wipes `build/web`, the `by-country` folder with
it: publishing that would give everyone the Türkiye shop. Always build with
the script before `firebase deploy`.

To see the other shop from where you are, run this in the browser console
and reload: `document.cookie = "firebase-country-override=ke"` (Kenya), or
`=tr` to go back. It only works on the published site, not locally.

### What the web server must do

Locally, `python3 tool/serve_web.py` serves `build/web` at
http://127.0.0.1:8080 with the SPA fallback below (plain
`python3 -m http.server` 404s on `/product/...` refreshes). It is for testing
only, not for real use.
A production host needs:

- **SPA fallback:** every path that isn't a file (`/product/p120`,
  `/compare?ids=…`, `/outfit`) must return `index.html` with status 200.
  Firebase Hosting: `"rewrites": [{"source": "**", "destination": "/index.html"}]`.
  Netlify: `/* /index.html 200` in `_redirects`. Nginx: `try_files $uri /index.html;`.
- **Compression:** gzip or, better, brotli for `.js`, `.json`, `.ttf`, `.otf`
  and `.wasm`. `main.dart.js` drops from about 3.9 MB to about 1.1 MB, the
  biggest single speed-up. Don't compress `.webp`/`.png` (already compressed).
- **Caching:** `index.html`, `flutter_bootstrap.js`, `version.json` and
  `manifest.json` with `Cache-Control: no-cache`, so a new release shows up
  at once; everything else (`main.dart.js*`, `assets/`, `canvaskit/`) with a
  long max-age (for example a week). Flutter's file names don't change between
  releases, so don't use `immutable` unless you add a version to the paths.
- **HTTPS** everywhere (Firebase, Netlify, Vercel and Cloudflare Pages do this
  for you), and HTTP redirected to HTTPS.

`web/flutter_bootstrap.js` starts the app without Flutter's deprecated service
worker, which used to delay every first visit by about 3 seconds.

## Not done yet

- **The product database is empty** until you add products. Add them from a
  spreadsheet: see `docs/adding-products.md`. Until then the shop shows
  empty pages.
- **Affiliate IDs are placeholders** (`lib/data/models/store.dart`) until
  an owner sets each store's tracking code in Admin → Stores.
- **Prices** are Turkish lira, written the Turkish way (`₺1.234,50`). The
  currency is set in one place, `lib/app/currency.dart`, and `OPFormat.price`
  (`lib/app/tokens.dart`) is the only code that writes a price. Prices come
  from the backend, already in lira.
- **Products, pictures and collections come only from Firestore**
  (`lib/services/product_service.dart`, format in
  `lib/services/product_document.dart`). There is no demo data in the app:
  with an empty database the pages show their empty states. A product's
  picture is its `imageUrl` (an `https://` link); without one it shows its
  drawn picture (`art`). Home-page collections are the optional `collections`
  collection: `{title, subtitle, productIds, order}`. The demo catalogue
  lives in `test/support/mock/` for the tests only.
- **Languages**: English, Turkish, Arabic, French and Somali (Account →
  Language). Arabic flips the layout right to left. Flutter's own labels
  (tooltips, date pickers) have no Somali, so they show in English there
  (`lib/l10n/fallback_localizations.dart`).
  Translations are built from `lib/l10n/parts/` with
  `python3 tool/merge_arb.py && flutter gen-l10n && python3 tool/gen_l10n_overrides.py`.
  Any text can also be changed live in Admin → Translations. Product names
  and descriptions in other languages are written in the product editor.
- **Outfit Builder pictures**: the layered photo model is ready but has no
  real art yet, so the drawn model shows. See `assets/model/README.md`;
  try the placeholder set with
  `flutter run -d chrome --dart-define=MODEL_ROOT=assets/model_placeholder`.
- **Contact email** comes from `--dart-define=CONTACT_EMAIL=...` at build
  time (`lib/app/site.dart`). Without it the Contact page shows a placeholder.
- **Link previews**: once the domain is known, make `og:image` and
  `twitter:image` in `web/index.html` full URLs and add `og:url`.
- **Trust pages** (About, Contact, Privacy, Terms, Affiliate disclosure,
  `lib/features/info/info_page.dart`) are plain-English drafts. Have them
  checked before launch.

## Admin guide

### Preview without signing in (this computer only)

To look around every admin page with made-up sample data, without an account:

```
flutter build web -t tool/admin_preview.dart -o build/admin_preview
python3 tool/serve_admin_preview.py      # then open http://localhost:5055/admin
```

Add `--dart-define=ROLE=editor` (or manager, support, viewer) to the build to see the panel as that role. The preview is never deployed (Hosting serves `build/web` only), uses an in-memory database, and forgets every change on reload. Buttons that need Cloud Functions show an error there.

The admin panel is part of the web app, at **`/admin`** (for example
`https://onepress.com.tr/admin`). The shop never links to it and search
engines are told to skip it (`web/robots.txt`). Shoppers never download it:
it loads only when someone opens `/admin`.

It uses the shop's own look (colours, fonts, buttons), has light and dark
mode, and works in English, Türkçe, العربية, Français and Soomaali. Arabic is
right to left. Each admin's theme and language are remembered for
them. Prices are Turkish lira (₺).

### Who can do what

| Role | Can do |
|---|---|
| **Owner** | Everything, including the admin team, settings, backups and tracking codes. |
| **Manager** | Everything except the admin team and settings. |
| **Editor** | Products, categories, collections, brands, content, marketing, translations. |
| **Support** | Support messages. Can look at users and sign-ins but not change them. |
| **Viewer** | Can look at everything their role allows, and change nothing. |

These rules are enforced by the database security rules (`firestore.rules`,
`storage.rules`) and the Cloud Functions, not only by the screens. A shopper
or visitor can't read or change admin data even by calling Firestore
directly; `tool/firebase/rules.test.mjs` proves it (run it with
`npm run test:emulator` in `tool/firebase`).

Security built in:
- Owners and managers must sign in with a code from an authenticator app
  (two-step verification).
- After 30 minutes with no activity, the panel signs you out.
- After 5 wrong passwords in 15 minutes, the account is locked for
  15 minutes. Owners can unlock it early under Sign-ins.
- Every change is written to the **Audit log**: who, what, before and after,
  when, and the country if known.
- API secret keys are never shown or stored in the panel.

### One-time set-up (owner)

Do these once, in order.

1. **Turn on sign-in methods.** Firebase console → Authentication → Sign-in
   method: enable **Email/Password** and **Google**.
2. **Turn on two-step verification.** Authentication → Settings → upgrade to
   *Firebase Authentication with Identity Platform*. Then in a terminal:
   ```
   gcloud auth application-default login
   cd tool/admin && npm install
   node enable_totp.mjs
   ```
   (Needs the Google Cloud CLI: https://cloud.google.com/sdk/docs/install.)
3. **Create your own account** in the shop: Log in → Sign up, or continue
   with Google. You choose your password; no script ever sees it.
4. **Make yourself the first owner**, from `tool/admin`:
   ```
   node make_owner.mjs your-email@example.com
   ```
   Then open `/admin`, sign in, and set up your authenticator app when asked
   (you have 7 days).
5. **Turn on Storage** (for product pictures and logos): Firebase console →
   Storage → *Get started*. Then deploy its rules:
   `firebase deploy --only storage`.
6. **Cloud Functions** (price sync, team, users, stats, backups) need the
   Blaze (pay-as-you-go) plan. Set the store API keys (next section), then
   `firebase deploy --only functions`.

### Store API keys (secrets)

Keys never go into the panel or the code. Each is kept in Firebase's secret
storage and only the price-update functions can read it. In a terminal in the
project folder, run the command and paste the key when asked:

```
firebase functions:secrets:set AMAZON_CREATORS_CREDENTIAL_ID
firebase functions:secrets:set AMAZON_CREATORS_CREDENTIAL_SECRET
firebase functions:secrets:set AMAZON_PARTNER_TAG
firebase functions:secrets:set TRENDYOL_API_KEY
firebase functions:secrets:set SHEIN_API_KEY
firebase deploy --only functions
```

The **tracking codes** added to store links (for example `&tag=yourname-21`)
are not secret. Owners set them in Admin → Stores.

### Adding another admin

Team → **Invite an admin**: type their email and pick a role. If they have no
account yet, one is created without a password, and you get a one-time link
to send them so they choose their own. Change a role or remove someone by
clicking their row. There is always at least one owner, and nobody can change
their own role.

### Everyday tasks

- **Add a product:** Products → Add. Fill in the name and description in each
  language (tabs with a dot are still missing), upload pictures (they are
  turned into WebP), add each store's price and link, then **Publish**.
  **Save draft** keeps it hidden from the shop. The preview shows the card,
  the model and the full page.
- **Many products at once:** Products → Import CSV (the template is
  `tool/seed/products-template.csv`). Rows with problems are listed and can
  be downloaded. Products → Export downloads the table.
- **Bulk changes:** tick rows in the products table to set the category,
  feature or unfeature, publish or unpublish, or delete. **Delete demo
  products** removes everything marked as demo.
- **Duplicates and broken links:** Products → Duplicates merges look-alike
  products, keeping all their store offers. Products → Link checker tests
  every store link.
- **Home page:** Home page → texts at the top, banners with start and end
  dates, the outfit on the model, featured products, and the order of the
  sections. Changes show in the shop when you press Save.
- **Coupons and campaigns:** they hide by themselves after their end date.
  A campaign has its own page at `/c/its-address`.
- **Static pages** (About, Contact, Privacy, Terms, Affiliate disclosure,
  FAQ): write the text in Pages and switch on *Show this text in the shop*.
  Until then, the built-in text shows. Start a line with `## ` for a heading
  (on the FAQ each heading is a question) and `- ` for a bullet.
- **Translations:** any text in the shop, in five languages. Edits go live
  without a new release. Export CSV, edit it in a spreadsheet, then import it.
- **Support:** messages from the Contact page. Set the status, assign them to
  someone, and press *Reply by email* to answer from your own mailbox.
  The shop has no reviews, so there is nothing to moderate.
- **Users:** open a shopper to disable or enable them, send a password
  reset, export their data (KVKK request), delete them, or add a team note.
- **Reports:** traffic, products, clicks and earnings, users and searches
  (including searches that found nothing), for any period, as CSV or PDF.
- **Earnings:** the estimate comes from clicks × the numbers in Stores. Import
  the stores' commission reports (CSV) to see the real figures.

### Visitor counts and privacy

The shop counts visits, store clicks and searches for the dashboard. It saves
no IP address and no personal data for guests: a random visit id, the device
type, the language, and a country guessed from the time zone. The admin
panel's country for sign-ins and changes comes from the web host's geo
headers when the host provides them; otherwise it is left blank.

### Backups

Every night the whole database is copied to the Cloud Storage bucket
`onepress-1e688-backups`, or the bucket set in Settings. Before the first one:

1. Create the bucket (Cloud console → Cloud Storage → Create, region
   `europe-west1`).
2. In Cloud console → IAM, give the **Default compute service account**
   (the one the functions run as) the role **Cloud Datastore Import Export
   Admin**. On the bucket, give the **Cloud Firestore Service Agent**
   (`service-<project number>@gcp-sa-firestore.iam.gserviceaccount.com`) the
   role **Storage Admin**.

Settings → Backups lists them and has **Back up now**. To restore (this
overwrites current data):
```
gcloud firestore import gs://onepress-1e688-backups/firestore/<date> --project onepress-1e688
```

### Weekly email

Settings → *Weekly summary email* sends visitors, clicks, estimated earnings
and sign-ups every Monday. It needs the **Trigger Email** Firebase extension,
set to the `mail` collection, with your SMTP details.

### Not built yet

- **Sending** push and email notifications: the settings and texts are saved
  (Notifications), but nothing sends them yet.
- **Store connections:** the Amazon, Trendyol and Shein price sources are
  stubs until each partner programme gives API access. Stores shows them as
  "Not connected", and *Sync now* changes no prices yet.
- **IP country:** only when the web host adds a country header (Firebase
  Hosting and Cloud Run don't by default; Cloudflare does).
- A full brute-force lock against direct calls to the sign-in API would need
  Identity Platform *blocking functions*. Firebase's own rate limits and
  two-step verification cover that case meanwhile.

### Selling directly later (orders, payments, shipping)

OnePress takes no payments and ships nothing; every purchase happens on the
store's site. To sell directly one day:

1. **Orders:** an `orders/{id}` collection (items, prices at order time,
   customer, address, status history) that only Cloud Functions write.
   Shoppers read their own orders, and support and managers read all.
2. **Payments:** a Turkish payment provider (iyzico, PayTR or Stripe), started
   from a Cloud Function. A webhook function marks orders paid; card details
   never touch Firestore.
3. **Stock:** a `stock` field per variant, decreased in the same transaction
   that creates the order.
4. **Shipping and returns:** carrier tracking numbers and return requests as
   order status steps, plus an admin page next to Support.
5. **Invoices:** e-Arşiv / e-Fatura through an integrator (Paraşüt, Logo,
   etc.), created by a function after payment.
6. **Roles:** a new `orders` area in `lib/admin/core/roles.dart` and in
   `firestore.rules`, with the audit trigger extended to `orders`.

## License

Copyright © 2026 OnePress. All rights reserved. The code is public for
viewing only; see [LICENSE](LICENSE). For permission to use it, contact the
owner.
