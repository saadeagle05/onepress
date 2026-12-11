# Firestore security rules

The rules live in `firestore.rules` at the project root. In short:

| Data | Who can read | Who can write |
|---|---|---|
| `products`, `collections` | Everyone | Nobody from the app. Only server tools using the Admin SDK (`tool/seed/seed.mjs`, Cloud Functions) |
| `users/<uid>` | That shopper only | That shopper only, with checked field types |
| `users/<uid>/saved`, `favorites`, `outfits`, `savedOutfits` | That shopper only | That shopper only |
| `clicks` | Nobody | Anyone can add one; it can't be changed or deleted |
| Anything else | Nobody | Nobody |

## Test the rules

The tests start a local copy of Firestore on port 8095, run, then stop it. They
don't touch the real database. Run these once from the project folder:

```
cd tool/firebase
npm install
```

Then, whenever the rules change:

```
cd tool/firebase
PATH="/opt/homebrew/opt/openjdk@21/bin:$PATH" npm run test:emulator
```

(The local Firestore needs Java. On this Mac it's installed with Homebrew but
isn't on the PATH, so the `PATH=` part points to it.)

## Put the rules live

```
firebase deploy --only firestore:rules
```
