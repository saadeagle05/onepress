# Outfit Builder model pictures

The Outfit Builder and the home page hero show a layered 2D model: one
**base** picture of the model, with a transparent **layer** picture for each
piece of clothing stacked on top. The app finds pictures by name, so adding
one needs no code change. Run `flutter build web` (or restart `flutter run`)
after adding pictures.

Until a base picture exists for the chosen skin tone and hair, the drawn
model shows instead.

## Picture rules

Every picture: **1024 × 1536 (2:3)**, the same pose, camera and lighting,
WebP (or PNG), under ~300 KB.

- **Base**: the whole model, opaque background.
- **Layers**: transparent background and the **full canvas size**, with the
  item exactly where it sits on the body. Don't crop them to the item.

## Where files go

| Picture | Path |
|---|---|
| Base, with hair | `<figure>/body/<tone>-<hair>-<hair colour>.webp` |
| Base, with hijab (woman) | `woman/body/<tone>-hijab-<hijab colour>.webp`, or `woman/body/<tone>-hijab.webp` plus `woman/extras/hijab-<hijab colour>.webp` on top |
| A product's layer | `<figure>/pieces/<product id>.webp` (e.g. `woman/pieces/p51.webp`) |
| Sunglasses / jewellery | `<figure>/extras/sunglasses.webp`, `<figure>/extras/jewellery.webp` |

- `<figure>`: `woman` or `man`
- `<tone>`: `light`, `light-medium`, `medium`, `medium-deep`, `deep`
- `<hair>`: `long` or `bob` (woman), `short` or `medium` (man)
- `<hair colour>`: `black`, `brunette`, `blonde`, `auburn`, `platinum`
- `<hijab colour>`: `black`, `navy`, `sand`, `blush`, `sage`, `white`

Stack order, bottom to top: base → bottom → shoes → top → jacket
(outerwear) → accessory → sunglasses, jewellery, hijab colour.

## Adding a product layer

1. Cut the item to the base pose on a transparent 1024 × 1536 canvas.
   Convert it with `cwebp -q 80 -alpha_q 90 top.png -o p02.webp`.
2. Save it as `assets/model/woman/pieces/<product id>.webp` (and/or
   `man/pieces/`). That's all, if the name matches the product id.
3. To use a different file name, or to override where the item goes, set
   these on the product (in `lib/data/mock/*.dart`, later in your real
   catalogue):

   ```dart
   layer: GarmentSlot.top,   // top, bottom, shoes, jacket (= outerwear), accessory
   layerImage: const {
     ModelFigure.woman: 'woman/pieces/p02.webp',   // relative to assets/model/
     ModelFigure.man: 'man/pieces/p02.webp',
   },
   ```

   Both are optional. Without `layer`, the slot comes from the subcategory
   and the drawing. The product photo on cards and product pages
   (`assets/images/products/`) stays separate.
4. If you add a new folder, list it under `assets:` in `pubspec.yaml`.

A piece the model may wear but that has no layer yet is still worn and
listed in "Your look" with **Preview coming soon**; it just isn't drawn.

## Who wears what

- Woman model: women's, men's and unisex items.
- Man model: men's and unisex items only.

Tag hoodies, T-shirts, sneakers and the like `gender: Gender.unisex` so the
man model can wear them too.

## Trying it with the placeholder set

`assets/model_placeholder/` has one base (woman, medium skin, long black
hair, the builder's defaults) and three layers: `p02` (white T-shirt, top),
`p51` (straight jeans, bottom) and `p09` (court sneakers, shoes). Run:

```sh
flutter run -d chrome --dart-define=MODEL_ROOT=assets/model_placeholder
```

Redraw them with `python3 tool/make_model_placeholders.py`. When the real
art is in `assets/model/`, delete `assets/model_placeholder/`, its lines in
`pubspec.yaml`, and the `layerImage` lines on p02, p51 and p09 if your file
names follow the `<figure>/pieces/<id>.webp` rule.
