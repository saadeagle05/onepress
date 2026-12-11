# Adding real products

Products go into the shop from a spreadsheet. You fill in the sheet, a tool
checks it, and a second tool uploads it to the Firebase database.

## 1. Fill in the sheet

Open `tool/seed/products-template.csv` in Google Sheets, Numbers or Excel.
Add one row per product, under the header row. Don't rename or remove the
header row's columns. You can leave optional columns empty.

| Column | Needed? | What to put | Example |
|---|---|---|---|
| `id` | optional | A short unique name. Leave it empty and one is made from brand + name. Only letters, digits, `-` and `_`. Keep it the same when you update the product. | `zara-black-midi-1` |
| `name` | **yes** | Product name, as the store shows it | `Siyah Saten Midi Elbise` |
| `brand` | **yes** | Brand | `Zara` |
| `subcategory` | **yes** | One from the list below | `women dresses` |
| `gender` | optional | `women`, `men` or `unisex`. Empty: women's and men's sections use their own, Tech and Home use unisex | `women` |
| `image_url` | **yes** | Link to the product photo, starting with `https://` | `https://cdn.dsmcdn.com/…jpg` |
| `description` | optional | A sentence or two | |
| `highlights` | optional | Short points, separated by `\|` | `Satin \| Midi length` |
| `details` | optional | `Label: value`, separated by `\|` | `Material: Polyester \| Fit: Regular` |
| `colors` | optional | `Name #hexcode`, separated by `\|` | `Black #000000 \| Ecru #EDE3D1` |
| `sizes` | optional | Separated by `\|` or `, ` | `S \| M \| L` |
| `rating` | optional | 0 to 5 | `4,5` |
| `review_count` | optional | Whole number | `1234` |
| `trending` | optional | `yes` shows it in Trending on the home page | `yes` |
| `amazon_price` | see below | Price now, in lira | `1.299,90` |
| `amazon_was_price` | optional | Price before a sale (higher than the price). Makes it show as on sale | `1.599,90` |
| `amazon_url` | see below | The product's own page on amazon.com.tr | `https://www.amazon.com.tr/dp/…` |
| `amazon_in_stock` | optional | `no` if it's sold out. Empty means in stock | `no` |
| `trendyol_…`, `shein_…` | see below | The same four columns for Trendyol and Shein | |
| `outfit_style` | optional | Lets the Outfit Builder use it: `shirt`, `tee`, `knit`, `dress`, `robe`, `trousers`, `skirt`, `shorts`, `sneakers`, `boots` | `dress` |
| `outfit_color` | optional | Colour on the model. Empty uses the first of `colors` | `Black #000000` |

**Store columns:** fill in the price and link for every store that sells the
product, and at least one store. Leave the other stores' columns empty. The
link must point to that store's site (a Trendyol link in the Trendyol column).

**Prices** can be written either way: `1.299,90`, `1299,90`, `1299.90`,
`₺1.299` and `1299 TL` all work.

**Subcategories** (write either form, capitals don't matter):

- Women: `women dresses`, `women jeans`, `women activewear`, `women handbags`, `women shoes`, `women coats-jackets`, `women swimwear`, `women beauty`
- Men: `men jeans`, `men shirts-tees`, `men overshirts`, `men sportswear`, `men shoes`, `men watches`, `men wallets-accessories`, `men grooming`
- Tech: `tech earbuds-headphones`, `tech smartwatches`, `tech phone-accessories`, `tech chargers-power-banks`, `tech speakers`
- Home: `home lamps`, `home bedding`, `home kitchen`, `home storage`, `home decor-candles`

**Photos:** use the store's own product photo link (right-click the photo →
Copy Image Address). Make sure the store's terms let you show it.

When you're done, save or export the sheet as **CSV** with the name
`products.csv` in the `tool/seed` folder (Google Sheets: File → Download →
Comma-separated values, then move the file there and rename it).

## 2. Check it

In Terminal, paste:

```sh
cd ~/Documents/shoopingApp/tool/seed && npm run import
```

If something's wrong it lists each problem with its row number and changes
nothing. Fix those rows, save the CSV again and run the same line again. When
it says `OK`, the products are ready in `tool/seed/products.json`.

## 3. Upload to the live database

This needs a key file once:

1. Open the [Firebase console](https://console.firebase.google.com/project/onepress-1e688/settings/serviceaccounts/adminsdk)
   → Project settings → Service accounts → **Generate new private key**.
2. Make a folder named `keys` inside `tool/seed` and move the downloaded
   file into it. Rename it `admin.json`. Never send this file to anyone; it is
   kept out of git.

Then paste:

```sh
cd ~/Documents/shoopingApp/tool/seed && GOOGLE_APPLICATION_CREDENTIALS=keys/admin.json npm run seed:production
```

Uploading again is safe: each product in the sheet is replaced with the new
row and keeps the date it was first added. Products you delete from the sheet
are **not** removed from the database; delete those in the Firebase console
(Firestore → `products`).

## Trying it on your computer first (optional)

```sh
cd ~/Documents/shoopingApp && firebase emulators:start --only firestore
```

and in a second Terminal window:

```sh
cd ~/Documents/shoopingApp/tool/seed && npm run seed:emulator
```

The made-up test catalogue is in `tool/seed/mock-products.json`. It can only go
to this local copy (`npm run seed:emulator -- --file mock-products.json`); the
upload tool refuses to send it to the live database.

## Prices after upload

Prices stay as you entered them until you upload the sheet again, or until the
automatic price updater (`functions/`) is switched on with the store keys.
