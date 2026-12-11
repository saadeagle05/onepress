# Product photos to replace (review of 2026-12-03)

Every screen now shows a product through one widget (`ProductPhoto`), so a
product looks the same on Home, Search, the product page, Saved, Compare and
the Outfit Builder. 50 of the 156 products have a photo; the other 106 show
their drawing everywhere.

The list below comes from each photo's Pixabay page name and tags in
`assets/images/products/credits.txt`, checked against the product title.
Only p49 and p70 were looked at on screen, so glance at the rest before
replacing.

## Wrong item: replace first

| Id  | Product | What the photo shows |
|-----|---------|----------------------|
| p82 | Men's Sandalwood Beard Oil | Portrait of an elderly farmer; no product. Replace before launch. |
| p70 | Men's Slim-Fit Dark Blue Stretch Jeans | Close-up of denim fabric only |
| p02 | Unisex White Organic Cotton T-Shirt | Flat lay of women's clothes (shorts, shoes) |
| p04 | Men's Blue Chambray Utility Shirt | Clothing rack in a shop |
| p11 | Unisex Sand Suede Runner Sneakers | Pink girls' sneakers |
| p26 | Sandalwood Scented Glass Candle | Tea lights |
| p30 | Black Metal Arc Floor Lamp | A whole furnished room |
| p39 | Men's Black Heavyweight Cotton T-Shirt | Portrait of a man in a striped T-shirt |
| p43 | Men's Camel Suede Desert Boots | Cowboy boots |
| p60 | Women's Black Quilted Crossbody Bag | Red clutch |
| p67 | Men's Olive Cotton Twill Overshirt | Woman modelling |
| p68 | Men's Black Quick-Dry Gym T-Shirt | Woman athlete |
| p69 | Men's Charcoal Crew-Neck Sweatshirt | Man in a black hoodie |
| p71 | Men's Black Jogger Track Pants | Man falling over, checked shirt |
| p76 | Men's Navy Cotton Baseball Cap | Red cap or helmet |
| p90 | 20,000mAh Power Bank | A data-centre room |

## Close, but not quite the product

| Id  | Product | What the photo shows |
|-----|---------|----------------------|
| p49 | Women's Blush Floral Chiffon Midi Dress | Floor-length beige dress (not midi, not floral) |
| p65 | Men's Navy Piqué Polo Shirt | Plain T-shirt, not a polo |
| p23 | Vitamin C Brightening Face Serum | Essential-oil bottle |
| p81 | Niacinamide Face Serum | Generic skincare scene |
| p52 | Women's Black Yoga Leggings | Studio shot of legs and shoes |

## Real brands on invented products

The catalogue's brands are invented, but these photos show a real brand,
which can confuse shoppers and may raise trademark questions:

p09 (Nike Air Force), p18 (Bose NC 700), p31 and p34 (Rolex), p73 (Brooks),
p79 (Calvin Klein), p84 (Casio), p88 (Apple AirPods Pro); p42 and p57 are
tagged Nike/Converse.

## How to replace one

1. Save the new picture as `assets/images/products/<id>.webp`, at most
   1200px on the long side and under 300 KB:
   `cwebp -q 80 -resize 1200 0 photo.jpg -o p70.webp`
2. Add or keep the id in `lib/ui/art/product_photo_ids.dart`.
3. Update the line in `credits.txt`.
4. Run `flutter test test/product_photos_test.dart`.
