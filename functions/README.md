# OnePress Cloud Functions

`updatePrices` runs every 6 hours (Istanbul time) in `europe-west1`. It asks
each store's **official** API for the current price of every product and
updates `prices.<store>` (price, inStock, updatedAt), `stores`, `lowestPrice`,
`lowestStore`, `onSale`, `previousPrice` and `updatedAt`, the same way the
app and the seed script work them out (`src/pricing.ts`).

**Not deployed.** Scheduled functions need the Blaze plan.

## Store sources (TODO)

`src/sources/amazon.ts`, `trendyol.ts` and `shein.ts` return no prices yet,
so a run changes nothing. No scraping: Amazon goes through the Creators
API once OnePress is eligible; Trendyol and SHEIN through their partner or
affiliate APIs. Each source's TODO lists the steps.

A store that is down or doesn't answer keeps its old prices. A product
changed while the run is going (by the seed script, for example) is skipped
until the next run.

## Commands

```sh
npm install
npm test                 # unit tests
npm run test:emulator    # plus a full run against the Firestore emulator (Java 21)
```

## Before deploying (needs the owner's OK)

1. Switch the project to Blaze.
2. Set every secret, even for stores not connected yet (any placeholder):
   ```sh
   firebase functions:secrets:set AMAZON_CREATORS_CREDENTIAL_ID
   firebase functions:secrets:set AMAZON_CREATORS_CREDENTIAL_SECRET
   firebase functions:secrets:set AMAZON_PARTNER_TAG
   firebase functions:secrets:set TRENDYOL_API_KEY
   firebase functions:secrets:set SHEIN_API_KEY
   ```
3. `firebase deploy --only functions`
