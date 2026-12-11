part of 'mock_catalog.dart';

/// The Home section: 6 best-selling products per subcategory.
final List<Product> _home = [
  // ── Lamps ─────────────────────────────────────────────────────────────────
  _product(
    id: 'p29',
    title: 'Linen-Shade Ceramic Table Lamp',
    brand: 'Maison Sable',
    sub: Subcategory.homeLamps,
    offers: [(Store.amazonTr, 389, null), (Store.trendyol, 369, null)],
    rating: 4.6,
    reviews: 157,
    art: const ProductArtSpec(
      ArtKind.lamp,
      Color(0xFFEDE3D1),
      accent: Color(0xFFC9A25C),
    ),
    colours: const [Fabric.ecru],
    sizes: _oneSize,
    description:
        'A brass-stemmed lamp with a pleated linen shade for warm light.',
    highlights: const ['Linen shade', 'Brass stem', 'E27 bulb'],
    specs: const {
      'Height': '46cm',
      'Shade': 'Linen',
      'Bulb': 'E27, not included',
    },
    trending: true,
  ),
  _product(
    id: 'p30',
    title: 'Black Metal Arc Floor Lamp',
    brand: 'Basalt Home',
    sub: Subcategory.homeLamps,
    offers: [(Store.amazonTr, 749, 899)],
    rating: 4.5,
    reviews: 98,
    art: const ProductArtSpec(
      ArtKind.lamp,
      Color(0xFF262626),
      accent: Color(0xFF3A3B3A),
    ),
    colours: const [Fabric.black],
    sizes: _oneSize,
    description: 'A sweeping arc lamp that lights a whole reading corner.',
    highlights: const ['Dimmable', 'Marble base', 'Adjustable arc'],
    specs: const {'Height': '190cm', 'Base': 'Marble', 'Bulb': 'E27, included'},
    dealIn: const Duration(hours: 5, minutes: 20),
  ),
  _product(
    id: 'p87',
    title: 'Brass Moroccan Table Lantern, 35cm',
    brand: 'Atelier Nord',
    sub: Subcategory.homeLamps,
    offers: [(Store.amazonTr, 169, null), (Store.trendyol, 149, 189)],
    rating: 4.5,
    reviews: 466,
    art: const ProductArtSpec(
      ArtKind.lamp,
      Color(0xFFC9A25C),
      accent: Color(0xFF6A4A3A),
    ),
    sizes: _oneSize,
    description:
        'A pierced brass lantern that throws patterned light across '
        'the room. For Ramadan, majlis and evenings.',
    highlights: const [
      'Pierced brass pattern',
      'Fits an E14 bulb',
      '35cm tall',
    ],
    specs: const {'Material': 'Brass-finish metal', 'Height': '35cm'},
  ),
  _product(
    id: 'p206',
    title: 'Rechargeable Cordless LED Table Lamp',
    brand: 'Lumen House',
    sub: Subcategory.homeLamps,
    offers: [(Store.shein, 69, null), (Store.amazonTr, 89, null)],
    rating: 4.6,
    reviews: 4760,
    art: const ProductArtSpec(
      ArtKind.lamp,
      Color(0xFFF2EBDD),
      accent: Color(0xFFC9A25C),
    ),
    colours: const [Fabric.ivory, Fabric.black, Fabric.gold],
    sizes: _oneSize,
    description:
        'A mushroom-shaped lamp with a touch dimmer that runs cord-free for '
        'a whole evening on the balcony or table.',
    highlights: const ['Cordless', 'Touch dimmer', '3 light colours'],
    specs: const {'Battery': 'Up to 12 hours', 'Height': '30 cm'},
    trending: true,
  ),
  _product(
    id: 'p207',
    title: 'Rattan Pendant Ceiling Lamp',
    brand: 'Casa Nomad',
    sub: Subcategory.homeLamps,
    offers: [(Store.trendyol, 189, 239), (Store.amazonTr, 209, null)],
    rating: 4.5,
    reviews: 1120,
    art: const ProductArtSpec(
      ArtKind.lamp,
      Color(0xFFD8C2A3),
      accent: Color(0xFF6A4A3A),
    ),
    sizes: _oneSize,
    description:
        'A hand-woven rattan shade that throws warm, patterned light across '
        'a dining table.',
    highlights: const ['Hand-woven rattan', 'Patterned light', 'E27 fitting'],
    specs: const {'Diameter': '45 cm', 'Bulb': 'E27, not included'},
  ),
  _product(
    id: 'p208',
    title: 'Sunset Projection Lamp with Remote',
    brand: 'Lumen House',
    sub: Subcategory.homeLamps,
    offers: [(Store.shein, 49, null), (Store.amazonTr, 65, null)],
    rating: 4.3,
    reviews: 6230,
    art: const ProductArtSpec(
      ArtKind.lamp,
      Color(0xFFC98A3D),
      accent: Color(0xFF262626),
    ),
    sizes: _oneSize,
    description:
        'Paints a glowing sunset across your wall, with 16 colours and a '
        'remote. A favourite for bedrooms and photos.',
    highlights: const ['16 colours', '180° rotating head', 'Remote control'],
    specs: const {'Power': 'USB', 'Height': '28 cm'},
  ),

  // ── Bedding ───────────────────────────────────────────────────────────────
  _product(
    id: 'p209',
    title: 'Stonewashed Linen Duvet Cover Set, Queen',
    brand: 'Dune Home',
    sub: Subcategory.homeBedding,
    offers: [(Store.amazonTr, 349, 429), (Store.trendyol, 369, null)],
    rating: 4.7,
    reviews: 2870,
    art: const ProductArtSpec(ArtKind.pillow, Color(0xFFD8C2A3)),
    colours: const [Fabric.sand, Fabric.white, Fabric.sage],
    sizes: const ['Single', 'Queen', 'King'],
    description:
        'Pure French linen, stonewashed until soft. Cool in summer, cosy in '
        'winter, and better with every wash.',
    highlights: const ['100% French linen', 'Stonewashed', '2 pillowcases'],
    specs: const {
      'Material': '100% linen',
      'Includes': 'Duvet cover, 2 pillowcases',
      'Care': 'Machine wash 40°',
    },
    trending: true,
  ),
  _product(
    id: 'p210',
    title: 'Egyptian Cotton Sheet Set, 400 Thread Count',
    brand: 'Dune Home',
    sub: Subcategory.homeBedding,
    offers: [(Store.amazonTr, 279, null), (Store.trendyol, 299, null)],
    rating: 4.6,
    reviews: 3410,
    art: const ProductArtSpec(ArtKind.pillow, Color(0xFFF7F5F0)),
    colours: const [Fabric.white, Fabric.ivory, Fabric.charcoal],
    sizes: const ['Single', 'Queen', 'King'],
    description:
        'Smooth, crisp sateen in long-staple Egyptian cotton, with deep '
        'pockets that fit thick mattresses.',
    highlights: const ['400 thread count', 'Deep pockets', 'Sateen weave'],
    specs: const {
      'Material': '100% Egyptian cotton',
      'Includes': 'Fitted sheet, flat sheet, 2 pillowcases',
    },
  ),
  _product(
    id: 'p211',
    title: 'Cooling Memory-Foam Pillow',
    brand: 'Restwell',
    sub: Subcategory.homeBedding,
    offers: [(Store.shein, 89, null), (Store.amazonTr, 109, null)],
    rating: 4.5,
    reviews: 5980,
    art: const ProductArtSpec(ArtKind.pillow, Color(0xFFE9ECEF)),
    sizes: _oneSize,
    description:
        'Contoured memory foam with a cooling gel layer that supports your '
        'neck and stays fresh through hot nights.',
    highlights: const ['Cooling gel', 'Neck support', 'Washable cover'],
    specs: const {'Size': '60 × 40 × 12 cm', 'Fill': 'Memory foam'},
  ),
  _product(
    id: 'p212',
    title: 'Chunky Knit Throw Blanket',
    brand: 'Dune Home',
    sub: Subcategory.homeBedding,
    offers: [(Store.trendyol, 159, 199), (Store.amazonTr, 179, null)],
    rating: 4.6,
    reviews: 1640,
    art: const ProductArtSpec(ArtKind.pillow, Color(0xFFEDE3D1)),
    colours: const [Fabric.ecru, Fabric.blush, Fabric.sage],
    sizes: _oneSize,
    description:
        'A hand-knitted chunky throw to drape over the bed or sofa. Soft, '
        'heavy and very cosy.',
    highlights: const ['Hand knitted', 'Chunky yarn', '130 × 170 cm'],
    specs: const {'Material': '100% acrylic chenille', 'Size': '130 × 170 cm'},
  ),
  _product(
    id: 'p213',
    title: 'Satin Pillowcases, Set of 2',
    brand: 'Restwell',
    sub: Subcategory.homeBedding,
    offers: [(Store.shein, 35, null), (Store.amazonTr, 45, null)],
    rating: 4.5,
    reviews: 7340,
    art: const ProductArtSpec(ArtKind.pillow, Color(0xFFE6C0B3)),
    colours: const [Fabric.blush, Fabric.ivory, Fabric.charcoal],
    sizes: _oneSize,
    description:
        'Silky-smooth satin that is kind to hair and skin, with a hidden '
        'envelope closure.',
    highlights: const ['Less frizz', 'Envelope closure', 'Set of 2'],
    specs: const {'Material': '100% polyester satin', 'Size': '50 × 75 cm'},
  ),
  _product(
    id: 'p214',
    title: 'Waterproof Quilted Mattress Protector',
    brand: 'Restwell',
    sub: Subcategory.homeBedding,
    offers: [(Store.amazonTr, 129, null), (Store.trendyol, 135, null)],
    rating: 4.6,
    reviews: 2210,
    art: const ProductArtSpec(ArtKind.pillow, Color(0xFFF7F5F0)),
    sizes: const ['Single', 'Queen', 'King'],
    description:
        'A soft quilted top with a silent waterproof layer, to keep your '
        'mattress fresh for years.',
    highlights: const ['Waterproof', 'Silent, breathable', 'Deep fitted skirt'],
    specs: const {'Material': 'Cotton top, TPU backing'},
  ),

  // ── Kitchen ───────────────────────────────────────────────────────────────
  _product(
    id: 'p27',
    title: 'Speckled Stoneware Coffee Mugs, Set of 2',
    brand: 'Basalt Home',
    sub: Subcategory.homeKitchen,
    offers: [(Store.trendyol, 79, null), (Store.shein, 59, null)],
    rating: 4.4,
    reviews: 645,
    art: const ProductArtSpec(ArtKind.mug, Color(0xFF9AA58B)),
    colours: const [Fabric.sage, Fabric.sand],
    sizes: const ['350ml'],
    description: 'Reactive-glaze stoneware mugs, each one slightly different.',
    highlights: const ['Set of 2', 'Dishwasher safe', 'Microwave safe'],
    specs: const {'Capacity': '350ml', 'Material': 'Stoneware'},
  ),
  _product(
    id: 'p86',
    title: 'Arabic Coffee Cups (Finjan) with Gold Rim, Set of 12',
    brand: 'Qasr',
    sub: Subcategory.homeKitchen,
    offers: [(Store.amazonTr, 79, 99), (Store.trendyol, 69, null)],
    rating: 4.6,
    reviews: 1720,
    art: const ProductArtSpec(
      ArtKind.mug,
      Color(0xFFF7F5F0),
      accent: Color(0xFFC9A25C),
    ),
    sizes: _oneSize,
    description:
        'Small porcelain finjan cups with a gold rim for serving '
        'gahwa to guests.',
    highlights: const ['Fine porcelain', 'Gold-tone rim', 'Set of 12'],
    specs: const {'Material': 'Porcelain', 'Capacity': '60ml each'},
  ),
  _product(
    id: 'p215',
    title: '5.5L Digital Air Fryer',
    brand: 'Kitchora',
    sub: Subcategory.homeKitchen,
    offers: [(Store.amazonTr, 299, 399), (Store.trendyol, 319, null)],
    rating: 4.7,
    reviews: 10400,
    art: const ProductArtSpec(
      ArtKind.mug,
      Color(0xFF3A3B3A),
      accent: Color(0xFFC8C8C4),
    ),
    colours: const [Fabric.charcoal, Fabric.white],
    sizes: _oneSize,
    description:
        'Crispy fries, wings and samosas with a spoon of oil. Eight presets '
        'and a basket big enough for a family.',
    highlights: const ['5.5 litres', '8 presets', 'Dishwasher-safe basket'],
    specs: const {'Capacity': '5.5 L', 'Power': '1700 W'},
    trending: true,
  ),
  _product(
    id: 'p216',
    title: 'Electric Gooseneck Kettle with Temperature Control',
    brand: 'Kitchora',
    sub: Subcategory.homeKitchen,
    offers: [(Store.amazonTr, 229, null), (Store.trendyol, 245, null)],
    rating: 4.6,
    reviews: 2380,
    art: const ProductArtSpec(
      ArtKind.mug,
      Color(0xFF262626),
      accent: Color(0xFFC9A25C),
    ),
    colours: const [Fabric.black, Fabric.white],
    sizes: _oneSize,
    description:
        'Precise pouring and exact temperatures for pour-over coffee and '
        'green tea, with a keep-warm mode.',
    highlights: const [
      'Exact temperature',
      'Keep-warm mode',
      'Gooseneck spout',
    ],
    specs: const {'Capacity': '0.9 L', 'Power': '1200 W'},
  ),
  _product(
    id: 'p217',
    title: 'Rechargeable Handheld Milk Frother',
    brand: 'Kitchora',
    sub: Subcategory.homeKitchen,
    offers: [(Store.shein, 29, null), (Store.amazonTr, 39, null)],
    rating: 4.5,
    reviews: 8120,
    art: const ProductArtSpec(
      ArtKind.mug,
      Color(0xFFC8C8C4),
      accent: Color(0xFF262626),
    ),
    sizes: _oneSize,
    description:
        'Café-style foam for lattes and karak in seconds. Charges by USB-C '
        'and stands on its own base.',
    highlights: const ['USB-C rechargeable', '3 speeds', 'Stainless whisk'],
    specs: const {'Battery': 'Around 30 uses per charge'},
  ),
  _product(
    id: 'p218',
    title: 'Personal Blender with 2 Travel Bottles',
    brand: 'Kitchora',
    sub: Subcategory.homeKitchen,
    offers: [(Store.trendyol, 149, 189), (Store.amazonTr, 159, null)],
    rating: 4.5,
    reviews: 3560,
    art: const ProductArtSpec(
      ArtKind.mug,
      Color(0xFF9AA58B),
      accent: Color(0xFF262626),
    ),
    colours: const [Fabric.sage, Fabric.white],
    sizes: _oneSize,
    description:
        'Blend smoothies and protein shakes straight into a bottle with a '
        'lid, then take it to work or the gym.',
    highlights: const ['2 × 600ml bottles', 'Crushes ice', 'BPA free'],
    specs: const {'Power': '400 W', 'Capacity': '600 ml'},
  ),

  // ── Storage ───────────────────────────────────────────────────────────────
  _product(
    id: 'p219',
    title: 'Woven Seagrass Storage Baskets, Set of 3',
    brand: 'Casa Nomad',
    sub: Subcategory.homeStorage,
    offers: [(Store.amazonTr, 149, 189), (Store.trendyol, 159, null)],
    rating: 4.7,
    reviews: 3180,
    art: const ProductArtSpec(
      ArtKind.basket,
      Color(0xFFD8C2A3),
      accent: Color(0xFF6A4A3A),
    ),
    sizes: _oneSize,
    description:
        'Three hand-woven seagrass baskets with handles, for toys, towels '
        'and throws. Nest them when empty.',
    highlights: const ['Hand woven', 'Set of 3 sizes', 'Carry handles'],
    specs: const {'Material': 'Natural seagrass', 'Sizes': 'S, M, L'},
    trending: true,
  ),
  _product(
    id: 'p220',
    title: 'Clear Stackable Fridge Organisers, Set of 6',
    brand: 'Tidyhaus',
    sub: Subcategory.homeStorage,
    offers: [(Store.shein, 59, null), (Store.amazonTr, 75, null)],
    rating: 4.6,
    reviews: 6740,
    art: const ProductArtSpec(
      ArtKind.basket,
      Color(0xFFE9ECEF),
      accent: Color(0xFFC8C8C4),
    ),
    sizes: _oneSize,
    description:
        'Clear bins that stack in the fridge or pantry so you can see '
        'everything at a glance.',
    highlights: const ['Set of 6', 'Stackable', 'BPA free'],
    specs: const {'Material': 'PET plastic', 'Pieces': '6'},
  ),
  _product(
    id: 'p221',
    title: 'Foldable Fabric Storage Cubes, Set of 4',
    brand: 'Tidyhaus',
    sub: Subcategory.homeStorage,
    offers: [(Store.amazonTr, 79, null), (Store.shein, 85, null)],
    rating: 4.5,
    reviews: 4290,
    art: const ProductArtSpec(
      ArtKind.basket,
      Color(0xFFCDC3B2),
      accent: Color(0xFF3A3B3A),
    ),
    colours: const [Fabric.stone, Fabric.charcoal],
    sizes: _oneSize,
    description:
        'Sturdy fabric cubes that fit standard shelving units and fold flat '
        'when you don’t need them.',
    highlights: const ['Fold flat', 'Fits cube shelves', 'Pull handles'],
    specs: const {'Size': '33 × 33 × 33 cm', 'Pieces': '4'},
  ),
  _product(
    id: 'p222',
    title: 'Under-Bed Storage Bags with Zip, Set of 2',
    brand: 'Tidyhaus',
    sub: Subcategory.homeStorage,
    offers: [(Store.shein, 45, null), (Store.trendyol, 55, null)],
    rating: 4.4,
    reviews: 2150,
    art: const ProductArtSpec(
      ArtKind.basket,
      Color(0xFF6F7278),
      accent: Color(0xFFF7F5F0),
    ),
    sizes: _oneSize,
    description:
        'Large zip-up bags with a clear window, for winter clothes and spare '
        'bedding under the bed.',
    highlights: const ['Clear window', 'Strong zip', 'Reinforced handles'],
    specs: const {'Size': '100 × 50 × 15 cm', 'Pieces': '2'},
  ),
  _product(
    id: 'p223',
    title: 'Expandable Bamboo Drawer Organiser',
    brand: 'Tidyhaus',
    sub: Subcategory.homeStorage,
    offers: [(Store.amazonTr, 69, 89), (Store.trendyol, 75, null)],
    rating: 4.6,
    reviews: 3020,
    art: const ProductArtSpec(
      ArtKind.basket,
      Color(0xFFC98A3D),
      accent: Color(0xFF8A5A3B),
    ),
    sizes: _oneSize,
    description:
        'A bamboo tray that slides wider to fit your drawer, with sections '
        'for cutlery, utensils or desk bits.',
    highlights: const ['Expands to fit', 'Natural bamboo', '7 sections'],
    specs: const {'Width': '30–48 cm', 'Material': 'Bamboo'},
  ),
  _product(
    id: 'p224',
    title: '360° Rotating Makeup Organiser',
    brand: 'Tidyhaus',
    sub: Subcategory.homeStorage,
    offers: [(Store.shein, 49, null), (Store.amazonTr, 59, null)],
    rating: 4.5,
    reviews: 5410,
    art: const ProductArtSpec(
      ArtKind.basket,
      Color(0xFFF7F5F0),
      accent: Color(0xFFE6C0B3),
    ),
    sizes: _oneSize,
    description:
        'A spinning organiser with adjustable shelves that keeps skincare '
        'and makeup tidy on a vanity or bathroom counter.',
    highlights: const ['Spins 360°', 'Adjustable shelves', 'Easy to clean'],
    specs: const {'Height': '32 cm', 'Material': 'Acrylic'},
  ),

  // ── Decor & Candles ───────────────────────────────────────────────────────
  _product(
    id: 'p25',
    title: 'Fig & Cedar Scented Soy Candle',
    brand: 'Lune & Co',
    sub: Subcategory.homeDecor,
    offers: [(Store.trendyol, 119, null), (Store.amazonTr, 129, null)],
    rating: 4.7,
    reviews: 388,
    art: const ProductArtSpec(
      ArtKind.candle,
      Color(0xFFC07052),
      accent: Color(0xFFEDE3D1),
    ),
    colours: const [Fabric.terracotta],
    sizes: const ['220g'],
    description: 'Green fig and cedarwood in a hand-glazed ceramic vessel.',
    highlights: const ['Soy wax', '45-hour burn', 'Reusable vessel'],
    specs: const {'Weight': '220g', 'Burn time': '45 hours', 'Wax': 'Soy'},
  ),
  _product(
    id: 'p26',
    title: 'Sandalwood Scented Glass Candle',
    brand: 'Halden',
    sub: Subcategory.homeDecor,
    offers: [(Store.amazonTr, 99, null)],
    rating: 4.3,
    reviews: 210,
    art: const ProductArtSpec(
      ArtKind.candle,
      Color(0xFFEDE3D1),
      accent: Color(0xFFF7F5F0),
    ),
    colours: const [Fabric.ecru],
    sizes: const ['180g'],
    description: 'Creamy sandalwood with a hint of cardamom.',
    highlights: const ['Soy wax', '35-hour burn', 'Cotton wick'],
    specs: const {'Weight': '180g', 'Burn time': '35 hours', 'Wax': 'Soy'},
    dealIn: const Duration(hours: 5, minutes: 20),
  ),
  _product(
    id: 'p85',
    title: 'Oud & Amber Scented Candle, 220g',
    brand: 'Maison Sable',
    sub: Subcategory.homeDecor,
    offers: [(Store.amazonTr, 89, null), (Store.trendyol, 79, null)],
    rating: 4.6,
    reviews: 842,
    art: const ProductArtSpec(
      ArtKind.candle,
      Color(0xFF6A4A3A),
      accent: Color(0xFFC9A25C),
    ),
    sizes: _oneSize,
    description:
        'A warm oud and amber candle in a reusable glass jar. Burns '
        'for about 45 hours.',
    highlights: const [
      'About 45 hours burn time',
      'Soy wax blend',
      'Reusable glass jar',
    ],
    specs: const {'Weight': '220g', 'Burn time': 'About 45 hours'},
  ),
  _product(
    id: 'p225',
    title: 'White Oud Reed Diffuser, 200ml',
    brand: 'Lumen House',
    sub: Subcategory.homeDecor,
    offers: [(Store.trendyol, 95, 119), (Store.amazonTr, 99, null)],
    rating: 4.6,
    reviews: 2640,
    art: const ProductArtSpec(
      ArtKind.candle,
      Color(0xFFF2EBDD),
      accent: Color(0xFF6A4A3A),
    ),
    sizes: _oneSize,
    description:
        'Soft white oud, amber and musk that scents a room for months, '
        'with no flame to watch.',
    highlights: const ['Lasts 3 months', 'Flame free', 'Oud, amber, musk'],
    specs: const {'Size': '200 ml', 'Reeds': '8'},
    trending: true,
  ),
  _product(
    id: 'p226',
    title: 'Ceramic Bud Vases, Set of 3',
    brand: 'Casa Nomad',
    sub: Subcategory.homeDecor,
    offers: [(Store.amazonTr, 89, null), (Store.shein, 79, null)],
    rating: 4.5,
    reviews: 1380,
    art: const ProductArtSpec(
      ArtKind.mug,
      Color(0xFFC07052),
      accent: Color(0xFFEDE3D1),
    ),
    colours: const [Fabric.terracotta, Fabric.ecru],
    sizes: _oneSize,
    description:
        'Three small matte-glazed vases in different shapes, for a single '
        'stem or a few dried grasses.',
    highlights: const ['Matte glaze', 'Set of 3', 'Handmade look'],
    specs: const {'Heights': '10, 13 and 16 cm', 'Material': 'Ceramic'},
  ),
  _product(
    id: 'p227',
    title: 'Round Rattan Wall Mirror, 60cm',
    brand: 'Casa Nomad',
    sub: Subcategory.homeDecor,
    offers: [(Store.trendyol, 199, null), (Store.amazonTr, 219, null)],
    rating: 4.6,
    reviews: 970,
    art: const ProductArtSpec(
      ArtKind.basket,
      Color(0xFFD8C2A3),
      accent: Color(0xFFE9ECEF),
    ),
    sizes: _oneSize,
    description:
        'A round mirror in a hand-woven rattan frame that brightens a hall '
        'or bedroom with a natural, coastal feel.',
    highlights: const ['Hand-woven frame', '60cm across', 'Ready to hang'],
    specs: const {'Diameter': '60 cm', 'Material': 'Rattan, glass'},
  ),
];
