part of 'mock_catalog.dart';

/// The Women section: 6 best-selling products per subcategory.
final List<Product> _women = [
  // ── Dresses ───────────────────────────────────────────────────────────────
  _product(
    id: 'p49',
    title: "Women's Blush Floral Chiffon Midi Dress",
    brand: 'Lune & Co',
    sub: Subcategory.womenDresses,
    offers: [(Store.shein, 99, null), (Store.trendyol, 115, null)],
    rating: 4.4,
    reviews: 2283,
    art: const ProductArtSpec(ArtKind.dress, Color(0xFFE6C0B3)),
    colours: const [Fabric.blush, Fabric.sage],
    sizes: _apparelSizes,
    garment: const GarmentSpec(
      GarmentType.midiDress,
      Fabric.blush,
      GarmentPattern.floral,
    ),
    description:
        'A light chiffon midi with a soft floral print, flutter '
        'sleeves and a smocked waist. Easy for brunch and holidays.',
    highlights: const [
      'Floral chiffon',
      'Smocked elastic waist',
      'Midi length',
    ],
    specs: const {
      'Material': '100% polyester chiffon',
      'Length': 'Midi',
      'Care': 'Machine wash cold',
    },
    trending: true,
  ),
  _product(
    id: 'p48',
    title: "Women's Sage Satin Long-Sleeve Maxi Dress",
    brand: 'Maison Sable',
    sub: Subcategory.womenDresses,
    offers: [(Store.amazonTr, 219, 269), (Store.shein, 189, null)],
    rating: 4.6,
    reviews: 1420,
    art: const ProductArtSpec(ArtKind.dress, Color(0xFF9AA58B)),
    colours: const [Fabric.sage, Fabric.blush, Fabric.black],
    sizes: _apparelSizes,
    garment: const GarmentSpec(GarmentType.maxiDress, Fabric.sage),
    description:
        'A modest satin maxi dress with long sleeves, a high neck and '
        'a tie waist. Elegant for weddings and dinners.',
    highlights: const ['Long sleeves, high neck', 'Tie waist', 'Fully lined'],
    specs: const {
      'Material': '97% polyester satin, 3% elastane',
      'Length': 'Maxi',
      'Care': 'Machine wash cold',
    },
    trending: true,
  ),
  _product(
    id: 'p50',
    title: "Women's Black Ribbed Knit Midi Dress",
    brand: 'Kaia',
    sub: Subcategory.womenDresses,
    offers: [
      (Store.shein, 79, null),
      (Store.trendyol, 89, null),
      (Store.amazonTr, 95, null),
    ],
    rating: 4.3,
    reviews: 1764,
    art: const ProductArtSpec(ArtKind.dress, Color(0xFF262626)),
    colours: const [Fabric.black, Fabric.camel, Fabric.stone],
    sizes: _apparelSizes,
    garment: const GarmentSpec(GarmentType.midiDress, Fabric.black),
    description:
        'A stretchy ribbed midi dress that keeps its shape. Wear it '
        'alone or under an open abaya.',
    highlights: const ['Stretch rib knit', 'Crew neck', 'Midi length'],
    specs: const {
      'Material': '95% viscose, 5% elastane',
      'Fit': 'Fitted',
      'Care': 'Machine wash 30°',
    },
  ),
  _product(
    id: 'p117',
    title: "Women's Terracotta Floral Tiered Maxi Dress",
    brand: 'Kaia',
    sub: Subcategory.womenDresses,
    offers: [
      (Store.shein, 99, null),
      (Store.trendyol, 115, null),
      (Store.amazonTr, 125, null),
    ],
    rating: 4.4,
    reviews: 2541,
    art: const ProductArtSpec(ArtKind.dress, Color(0xFFC07052)),
    colours: const [Fabric.terracotta, Fabric.sage],
    sizes: _apparelSizes,
    garment: const GarmentSpec(
      GarmentType.maxiDress,
      Fabric.terracotta,
      GarmentPattern.floral,
    ),
    description:
        'Three soft tiers of floral cotton voile with puff sleeves. '
        'A light, happy dress for brunches and holidays.',
    highlights: const ['Cotton voile', 'Tiered skirt', 'Puff sleeves'],
    specs: const {
      'Material': '100% cotton',
      'Length': 'Maxi',
      'Care': 'Machine wash 30°',
    },
  ),
  _product(
    id: 'p118',
    title: "Women's Burgundy Wrap Midi Dress",
    brand: 'Halden',
    sub: Subcategory.womenDresses,
    offers: [(Store.amazonTr, 169, null), (Store.trendyol, 159, null)],
    rating: 4.5,
    reviews: 742,
    art: const ProductArtSpec(ArtKind.dress, Color(0xFF6E2A36)),
    colours: const [Fabric.burgundy, Fabric.navy, Fabric.black],
    sizes: _apparelSizes,
    garment: const GarmentSpec(GarmentType.midiDress, Fabric.burgundy),
    description:
        'A flattering wrap dress in soft crepe jersey with long sleeves '
        'and a flowing midi skirt. Office to dinner without a change.',
    highlights: const ['True wrap front', 'Crepe jersey', 'Long sleeves'],
    specs: const {
      'Material': '95% polyester, 5% elastane',
      'Length': 'Midi',
      'Care': 'Machine wash cold',
    },
    previousPrice: 189,
  ),
  _product(
    id: 'p92',
    title: "Women's Navy Linen Shirt Dress with Belt",
    brand: 'Atelier Nord',
    sub: Subcategory.womenDresses,
    offers: [(Store.trendyol, 159, 199), (Store.amazonTr, 175, null)],
    rating: 4.5,
    reviews: 806,
    art: const ProductArtSpec(ArtKind.dress, Color(0xFF2E3B53)),
    colours: const [Fabric.navy, Fabric.sand, Fabric.white],
    sizes: _apparelSizes,
    garment: const GarmentSpec(GarmentType.shirtDress, Fabric.navy),
    description:
        'A breezy linen shirt dress with long sleeves, a button front '
        'and a tie belt. Smart for work and weekends.',
    highlights: const [
      'Linen blend',
      'Long sleeves, button front',
      'Removable tie belt',
    ],
    specs: const {
      'Material': '55% linen, 45% cotton',
      'Length': 'Midi',
      'Care': 'Machine wash cold',
    },
  ),

  // ── Jeans ─────────────────────────────────────────────────────────────────
  _product(
    id: 'p51',
    title: "Women's High-Waist Straight Blue Denim Jeans",
    brand: 'Field Studio',
    sub: Subcategory.womenJeans,
    offers: [
      (Store.trendyol, 139, 169),
      (Store.amazonTr, 149, null),
      (Store.shein, 119, null),
    ],
    rating: 4.5,
    reviews: 4108,
    art: const ProductArtSpec(ArtKind.trousers, Color(0xFF5E7491)),
    colours: const [Fabric.denim, Fabric.black],
    sizes: _apparelSizes,
    garment: const GarmentSpec(
      GarmentType.straightJeans,
      Fabric.denim,
      GarmentPattern.denim,
    ),
    description:
        'Classic straight-leg jeans with a high waist and a little '
        'stretch. The pair that goes with everything.',
    highlights: const ['High rise', 'Straight leg', 'Comfort stretch'],
    specs: const {
      'Material': '98% cotton, 2% elastane',
      'Rise': 'High',
      'Care': 'Machine wash 30°',
    },
    trending: true,
    // Outfit Builder layer (example of the explicit format; the
    // placeholder picture is in assets/model_placeholder/).
    layer: GarmentSlot.bottom,
    layerImage: const {ModelFigure.woman: 'woman/pieces/p51.webp'},
  ),
  _product(
    id: 'p140',
    title: "Women's Light Blue Wide-Leg Jeans",
    brand: 'Indigo Row',
    sub: Subcategory.womenJeans,
    offers: [(Store.shein, 119, 149), (Store.trendyol, 135, null)],
    rating: 4.6,
    reviews: 5210,
    art: const ProductArtSpec(ArtKind.trousers, Color(0xFF8FA6C1)),
    colours: const [Fabric.denim, Fabric.ecru],
    sizes: _womenJeanSizes,
    garment: const GarmentSpec(
      GarmentType.wideLegJeans,
      Fabric.lightDenim,
      GarmentPattern.denim,
    ),
    description:
        'High-rise jeans with a long, fluid wide leg in soft rigid denim. '
        'Dress them down by day and up with heels at night.',
    highlights: const ['High rise', 'Full-length wide leg', '100% cotton'],
    specs: const {
      'Material': '100% cotton denim',
      'Rise': 'High',
      'Inseam': '81cm',
      'Care': 'Machine wash 30°',
    },
    trending: true,
  ),
  _product(
    id: 'p141',
    title: "Women's Black Skinny Stretch Jeans",
    brand: 'Indigo Row',
    sub: Subcategory.womenJeans,
    offers: [(Store.shein, 109, null), (Store.amazonTr, 129, null)],
    rating: 4.5,
    reviews: 3870,
    art: const ProductArtSpec(ArtKind.trousers, Color(0xFF262626)),
    colours: const [Fabric.black, Fabric.charcoal],
    sizes: _womenJeanSizes,
    garment: const GarmentSpec(
      GarmentType.skinnyJeans,
      Fabric.black,
      GarmentPattern.denim,
    ),
    description:
        'Super-stretch skinny jeans that hold their shape all day and keep '
        'their deep black wash after many washes.',
    highlights: const ['Super stretch', 'Fade resistant', 'Mid rise'],
    specs: const {
      'Material': '92% cotton, 6% polyester, 2% elastane',
      'Rise': 'Mid',
      'Care': 'Wash inside out, cold',
    },
  ),
  _product(
    id: 'p142',
    title: "Women's Mid-Blue Mom Jeans",
    brand: 'Lune & Co',
    sub: Subcategory.womenJeans,
    offers: [(Store.trendyol, 149, null)],
    rating: 4.4,
    reviews: 1960,
    art: const ProductArtSpec(ArtKind.trousers, Color(0xFF5E7491)),
    colours: const [Fabric.denim],
    sizes: _womenJeanSizes,
    garment: const GarmentSpec(
      GarmentType.straightJeans,
      Fabric.denim,
      GarmentPattern.denim,
    ),
    description:
        'Relaxed through the hip with a tapered ankle and a vintage mid-blue '
        'wash. Roll the hem for a cropped look.',
    highlights: const ['Relaxed fit', 'Tapered leg', 'Vintage wash'],
    specs: const {
      'Material': '100% cotton denim',
      'Rise': 'High',
      'Care': 'Machine wash 30°',
    },
  ),
  _product(
    id: 'p143',
    title: "Women's Ecru Straight-Leg Jeans",
    brand: 'Maison Sable',
    sub: Subcategory.womenJeans,
    offers: [(Store.amazonTr, 169, 199)],
    rating: 4.5,
    reviews: 842,
    art: const ProductArtSpec(ArtKind.trousers, Color(0xFFEDE3D1)),
    colours: const [Fabric.ecru, Fabric.denim],
    sizes: _womenJeanSizes,
    garment: const GarmentSpec(GarmentType.straightJeans, Fabric.ecru),
    description:
        'Clean straight-leg jeans in undyed ecru denim. A softer alternative '
        'to white that pairs with every colour.',
    highlights: const ['Straight leg', 'Undyed ecru denim', 'Ankle length'],
    specs: const {
      'Material': '99% cotton, 1% elastane',
      'Rise': 'High',
      'Care': 'Machine wash 30°',
    },
  ),
  _product(
    id: 'p144',
    title: "Women's Dark-Wash Flared Jeans",
    brand: 'Indigo Row',
    sub: Subcategory.womenJeans,
    offers: [(Store.shein, 125, null), (Store.trendyol, 139, null)],
    rating: 4.5,
    reviews: 2235,
    art: const ProductArtSpec(ArtKind.trousers, Color(0xFF2E3B53)),
    colours: const [Fabric.navy, Fabric.black],
    sizes: _womenJeanSizes,
    garment: const GarmentSpec(
      GarmentType.wideLegJeans,
      Fabric.navy,
      GarmentPattern.denim,
    ),
    description:
        'A seventies flare in deep indigo denim with a little stretch. Long '
        'enough to wear with a heel.',
    highlights: const ['Flared leg', 'Comfort stretch', 'Extra long'],
    specs: const {
      'Material': '98% cotton, 2% elastane',
      'Rise': 'High',
      'Inseam': '84cm',
    },
  ),

  // ── Activewear ────────────────────────────────────────────────────────────
  _product(
    id: 'p52',
    title: "Women's Black High-Waist Yoga Leggings",
    brand: 'Basalt',
    sub: Subcategory.womenActivewear,
    offers: [
      (Store.amazonTr, 89, null),
      (Store.shein, 59, null),
      (Store.trendyol, 69, null),
    ],
    rating: 4.6,
    reviews: 5230,
    art: const ProductArtSpec(ArtKind.trousers, Color(0xFF262626)),
    colours: const [Fabric.black, Fabric.navy, Fabric.olive],
    sizes: _apparelSizes,
    garment: const GarmentSpec(GarmentType.leggings, Fabric.black),
    description:
        'Soft, squat-proof leggings with a wide high waistband and a '
        'hidden pocket. For the gym, yoga or errands.',
    highlights: const [
      'Squat-proof fabric',
      'Hidden waistband pocket',
      'Four-way stretch',
    ],
    specs: const {
      'Material': '75% nylon, 25% elastane',
      'Rise': 'High',
      'Care': 'Machine wash cold',
    },
    trending: true,
  ),
  _product(
    id: 'p93',
    title: "Unisex Charcoal Oversized Fleece Hoodie",
    brand: 'Kaia',
    sub: Subcategory.womenActivewear,
    gender: Gender.unisex,
    offers: [(Store.shein, 69, null), (Store.trendyol, 89, null)],
    rating: 4.4,
    reviews: 1940,
    art: const ProductArtSpec(ArtKind.knit, Color(0xFF3A3B3A)),
    colours: const [Fabric.charcoal, Fabric.blush, Fabric.sand],
    sizes: _apparelSizes,
    garment: const GarmentSpec(GarmentType.hoodie, Fabric.charcoal),
    description:
        'A soft, roomy hoodie with brushed fleece inside and a front '
        'pocket. Cosy for flights, cold offices and home.',
    highlights: const [
      'Brushed fleece inside',
      'Oversized fit',
      'Kangaroo pocket',
    ],
    specs: const {
      'Material': '80% cotton, 20% polyester',
      'Fit': 'Oversized',
      'Care': 'Machine wash 30°',
    },
  ),
  _product(
    id: 'p145',
    title: "Women's Sage Seamless Sports Tank Top",
    brand: 'Pulse Active',
    sub: Subcategory.womenActivewear,
    offers: [(Store.shein, 59, 79), (Store.amazonTr, 69, null)],
    rating: 4.6,
    reviews: 3140,
    art: const ProductArtSpec(ArtKind.tee, Color(0xFF9AA58B)),
    colours: const [Fabric.sage, Fabric.black, Fabric.blush],
    sizes: _apparelSizes,
    garment: const GarmentSpec(GarmentType.tankTop, Fabric.sage),
    description:
        'A seamless, sweat-wicking tank that stays put through yoga, runs '
        'and gym sessions.',
    highlights: const ['Seamless knit', 'Sweat wicking', 'Four-way stretch'],
    specs: const {
      'Material': '88% nylon, 12% elastane',
      'Fit': 'Fitted',
      'Care': 'Machine wash cold',
    },
    trending: true,
  ),
  _product(
    id: 'p146',
    title: "Women's Black Pleated Tennis Skirt with Shorts",
    brand: 'Pulse Active',
    sub: Subcategory.womenActivewear,
    offers: [(Store.trendyol, 89, null)],
    rating: 4.5,
    reviews: 1420,
    art: const ProductArtSpec(ArtKind.skirt, Color(0xFF262626)),
    colours: const [Fabric.black, Fabric.white],
    sizes: _apparelSizes,
    garment: const GarmentSpec(GarmentType.pleatedSkirt, Fabric.black),
    description:
        'A swingy pleated skirt with built-in shorts and a phone pocket, for '
        'padel, tennis or the school run.',
    highlights: const ['Built-in shorts', 'Phone pocket', 'Quick dry'],
    specs: const {
      'Material': '87% polyester, 13% elastane',
      'Length': '36cm',
      'Care': 'Machine wash cold',
    },
  ),
  _product(
    id: 'p147',
    title: "Women's Navy High-Waist Running Shorts",
    brand: 'Pulse Active',
    sub: Subcategory.womenActivewear,
    offers: [(Store.shein, 49, null), (Store.amazonTr, 59, null)],
    rating: 4.4,
    reviews: 2680,
    art: const ProductArtSpec(ArtKind.shorts, Color(0xFF2E3B53)),
    colours: const [Fabric.navy, Fabric.black],
    sizes: _apparelSizes,
    garment: const GarmentSpec(GarmentType.shorts, Fabric.navy),
    description:
        'Light running shorts with a wide waistband, an inner brief and a '
        'zip pocket for keys.',
    highlights: const ['Inner brief', 'Zip pocket', 'Reflective details'],
    specs: const {
      'Material': '100% recycled polyester',
      'Inseam': '8cm',
      'Care': 'Machine wash cold',
    },
  ),
  _product(
    id: 'p148',
    title: "Women's Blush Zip-Up Training Jacket",
    brand: 'Kinetic Studio',
    sub: Subcategory.womenActivewear,
    offers: [(Store.amazonTr, 149, 189), (Store.trendyol, 165, null)],
    rating: 4.6,
    reviews: 960,
    art: const ProductArtSpec(ArtKind.knit, Color(0xFFE6C0B3)),
    colours: const [Fabric.blush, Fabric.black],
    sizes: _apparelSizes,
    garment: const GarmentSpec(GarmentType.trackJacket, Fabric.blush),
    description:
        'A fitted, brushed-inside jacket with thumbholes, for warm-ups and '
        'cold air-conditioned gyms.',
    highlights: const ['Brushed inside', 'Thumbholes', 'Full zip'],
    specs: const {
      'Material': '75% nylon, 25% elastane',
      'Fit': 'Fitted',
      'Care': 'Machine wash cold',
    },
  ),

  // ── Handbags ──────────────────────────────────────────────────────────────
  _product(
    id: 'p13',
    title: "Women's Brown Structured Leather Tote Bag",
    brand: 'Maison Sable',
    sub: Subcategory.womenHandbags,
    offers: [(Store.amazonTr, 529, null), (Store.trendyol, 549, null)],
    rating: 4.7,
    reviews: 701,
    art: const ProductArtSpec(
      ArtKind.handbag,
      Color(0xFF6A4A3A),
      accent: Color(0xFFC9A25C),
    ),
    colours: const [Fabric.cocoa, Fabric.black, Fabric.sand],
    sizes: _oneSize,
    garment: const GarmentSpec(GarmentType.bag, Fabric.brown),
    description:
        'A clean-lined tote in pebbled leather that fits a 14-inch laptop '
        'and everything else.',
    highlights: const [
      'Pebbled leather',
      'Fits a 14" laptop',
      'Magnetic closure',
    ],
    specs: const {
      'Material': 'Leather',
      'Size': '38 × 28 × 14cm',
      'Strap drop': '24cm',
    },
    trending: true,
  ),
  _product(
    id: 'p14',
    title: "Women's Rust Mini Shoulder Bag",
    brand: 'Lune & Co',
    sub: Subcategory.womenHandbags,
    offers: [(Store.shein, 99, 139)],
    rating: 4.2,
    reviews: 1882,
    art: const ProductArtSpec(
      ArtKind.handbag,
      Color(0xFFB3563B),
      accent: Color(0xFFC9A25C),
    ),
    colours: const [Fabric.rust, Fabric.black],
    sizes: _oneSize,
    garment: const GarmentSpec(GarmentType.bag, Fabric.rust),
    description: 'A small structured shoulder bag with a gold-tone clasp.',
    highlights: const ['Vegan leather', 'Gold-tone clasp', 'Adjustable strap'],
    specs: const {'Material': 'Polyurethane', 'Size': '22 × 14 × 7cm'},
    dealIn: const Duration(hours: 5, minutes: 20),
  ),
  _product(
    id: 'p60',
    title: "Women's Black Quilted Crossbody Bag with Gold Chain",
    brand: 'Maison Sable',
    sub: Subcategory.womenHandbags,
    offers: [
      (Store.shein, 79, null),
      (Store.trendyol, 99, null),
      (Store.amazonTr, 119, 149),
    ],
    rating: 4.5,
    reviews: 2641,
    art: const ProductArtSpec(
      ArtKind.handbag,
      Color(0xFF262626),
      accent: Color(0xFFC9A25C),
    ),
    colours: const [Fabric.black, Fabric.blush, Fabric.stone],
    sizes: _oneSize,
    garment: const GarmentSpec(GarmentType.bag, Fabric.black),
    description:
        'A small quilted crossbody bag on a gold-tone chain strap. '
        'Fits a phone, cards and keys.',
    highlights: const [
      'Quilted faux leather',
      'Gold-tone chain strap',
      'Magnetic flap',
    ],
    specs: const {'Material': 'Faux leather', 'Size': '20 × 13 × 6cm'},
    trending: true,
  ),
  _product(
    id: 'p62',
    title: "Women's Soft Leather Hobo Shoulder Bag, Camel",
    brand: 'Atelier Nord',
    sub: Subcategory.womenHandbags,
    offers: [(Store.amazonTr, 329, null), (Store.trendyol, 299, 349)],
    rating: 4.6,
    reviews: 544,
    art: const ProductArtSpec(
      ArtKind.handbag,
      Color(0xFFB7895D),
      accent: Color(0xFFC9A25C),
    ),
    colours: const [Fabric.camel, Fabric.black],
    sizes: _oneSize,
    garment: const GarmentSpec(GarmentType.bag, Fabric.camel),
    description:
        'A roomy slouchy shoulder bag in soft leather, big enough for '
        'a laptop sleeve and the day’s essentials.',
    highlights: const ['Soft leather', 'Zip top', 'Inner zip pocket'],
    specs: const {'Material': 'Leather', 'Size': '38 × 30 × 12cm'},
  ),
  _product(
    id: 'p130',
    title: "Women's Pearl-Beaded Evening Clutch",
    brand: 'Dar Lulu',
    sub: Subcategory.womenHandbags,
    offers: [(Store.amazonTr, 149, null), (Store.trendyol, 139, null)],
    rating: 4.6,
    reviews: 712,
    art: const ProductArtSpec(
      ArtKind.handbag,
      Color(0xFFF2EBDD),
      accent: Color(0xFFC9A25C),
    ),
    colours: const [Fabric.ivory, Fabric.black],
    sizes: _oneSize,
    garment: const GarmentSpec(GarmentType.bag, Fabric.ivory),
    description:
        'A hard-case clutch covered in faux pearls, with a gold clasp '
        'and a detachable chain. For weddings and Eid nights.',
    highlights: const [
      'Faux pearl beading',
      'Detachable chain',
      'Fits a phone',
    ],
    specs: const {'Material': 'Resin pearls, metal frame'},
  ),
  _product(
    id: 'p131',
    title: "Women's Sand Large Leather Tote Bag",
    brand: 'Atelier Nord',
    sub: Subcategory.womenHandbags,
    offers: [(Store.amazonTr, 279, 329), (Store.trendyol, 289, null)],
    rating: 4.7,
    reviews: 958,
    art: const ProductArtSpec(
      ArtKind.handbag,
      Color(0xFFD8C2A3),
      accent: Color(0xFFC9A25C),
    ),
    colours: const [Fabric.sand, Fabric.black, Fabric.camel],
    sizes: _oneSize,
    garment: const GarmentSpec(GarmentType.bag, Fabric.sand),
    description:
        'A roomy everyday tote in soft pebbled leather with a zip '
        'pocket. Fits a laptop, a water bottle and the rest.',
    highlights: const [
      'Pebbled leather',
      'Fits a 14" laptop',
      'Inner zip pocket',
    ],
    specs: const {'Material': 'Cow leather', 'Size': '40 × 30 × 14 cm'},
    trending: true,
  ),

  // ── Shoes ─────────────────────────────────────────────────────────────────
  _product(
    id: 'p09',
    title: "Unisex White Leather Court Sneakers",
    brand: 'Oro',
    sub: Subcategory.womenShoes,
    gender: Gender.unisex,
    offers: [(Store.amazonTr, 319, null), (Store.trendyol, 299, null)],
    rating: 4.8,
    reviews: 3021,
    art: const ProductArtSpec(ArtKind.sneakers, Color(0xFFF7F5F0)),
    colours: const [Fabric.white, Fabric.black],
    sizes: _womenShoeSizes,
    garment: const GarmentSpec(GarmentType.sneakers, Fabric.white),
    description:
        'Minimal court sneakers in smooth full-grain leather on a stitched '
        'rubber cupsole. They go with everything.',
    highlights: const [
      'Full-grain leather',
      'Stitched cupsole',
      'Cushioned insole',
    ],
    specs: const {'Upper': 'Leather', 'Sole': 'Rubber', 'Fit': 'True to size'},
    trending: true,
    // Outfit Builder layer (example of the explicit format; the
    // placeholder picture is in assets/model_placeholder/).
    layer: GarmentSlot.shoes,
    layerImage: const {ModelFigure.woman: 'woman/pieces/p09.webp'},
  ),
  _product(
    id: 'p12',
    title: "Women's Camel Lace-Up Ankle Boots",
    brand: 'Halden',
    sub: Subcategory.womenShoes,
    offers: [(Store.trendyol, 389, null), (Store.amazonTr, 412, null)],
    rating: 4.6,
    reviews: 233,
    art: const ProductArtSpec(ArtKind.boots, Color(0xFFB7895D)),
    colours: const [Fabric.camel, Fabric.black],
    sizes: _womenShoeSizes,
    garment: const GarmentSpec(GarmentType.boots, Fabric.camel),
    description:
        'Rugged nubuck ankle boots with a lug sole, broken in from the '
        'first wear.',
    highlights: const ['Nubuck leather', 'Lug sole', 'Padded collar'],
    specs: const {'Upper': 'Nubuck', 'Heel': '3.5cm', 'Sole': 'Rubber lug'},
    previousPrice: 429,
  ),
  _product(
    id: 'p57',
    title: "Women's White Chunky Platform Sneakers",
    brand: 'Oro',
    sub: Subcategory.womenShoes,
    offers: [
      (Store.trendyol, 199, 249),
      (Store.amazonTr, 219, null),
      (Store.shein, 149, null),
    ],
    rating: 4.5,
    reviews: 3018,
    art: const ProductArtSpec(ArtKind.sneakers, Color(0xFFF7F5F0)),
    colours: const [Fabric.white, Fabric.blush],
    sizes: _womenShoeSizes,
    garment: const GarmentSpec(GarmentType.sneakers, Fabric.white),
    description:
        'Clean white sneakers on a thick platform sole for extra '
        'height and cushioning.',
    highlights: const [
      '4cm platform sole',
      'Cushioned insole',
      'Faux leather upper',
    ],
    specs: const {'Upper': 'Faux leather', 'Sole': 'Rubber', 'Platform': '4cm'},
    trending: true,
  ),
  _product(
    id: 'p126',
    title: "Women's Black Pointed-Toe Stiletto Heels",
    brand: 'Rosa Milano',
    sub: Subcategory.womenShoes,
    offers: [(Store.amazonTr, 199, null), (Store.trendyol, 185, 229)],
    rating: 4.5,
    reviews: 1366,
    art: const ProductArtSpec(
      ArtKind.heels,
      Color(0xFF262626),
      accent: Color(0xFF6A4A3A),
    ),
    colours: const [Fabric.black, Fabric.blush, Fabric.gold],
    sizes: _womenShoeSizes,
    garment: const GarmentSpec(GarmentType.heels, Fabric.black),
    description:
        'A classic pointed pump on a 9 cm stiletto, with a cushioned '
        'insole for long evenings.',
    highlights: const [
      '9 cm stiletto heel',
      'Cushioned insole',
      'Faux-leather upper',
    ],
    specs: const {'Upper': 'Faux leather', 'Heel': '9 cm', 'Sole': 'Rubber'},
    trending: true,
  ),
  _product(
    id: 'p127',
    title: "Women's Nude Block-Heel Pumps",
    brand: 'Rosa Milano',
    sub: Subcategory.womenShoes,
    offers: [(Store.trendyol, 159, null), (Store.amazonTr, 169, null)],
    rating: 4.6,
    reviews: 903,
    art: const ProductArtSpec(
      ArtKind.heels,
      Color(0xFFD8C2A3),
      accent: Color(0xFF6A4A3A),
    ),
    colours: const [Fabric.sand, Fabric.black],
    sizes: _womenShoeSizes,
    garment: const GarmentSpec(GarmentType.heels, Fabric.nude),
    description:
        'Everyday pumps on a stable 6 cm block heel. Elegant at work, '
        'comfortable all day.',
    highlights: const ['6 cm block heel', 'Padded footbed', 'Almond toe'],
    specs: const {'Upper': 'Suede', 'Heel': '6 cm', 'Sole': 'Rubber'},
  ),
  _product(
    id: 'p129',
    title: "Women's Blush Knit Running Sneakers",
    brand: 'Stride Lab',
    sub: Subcategory.womenShoes,
    offers: [(Store.amazonTr, 179, 219), (Store.shein, 129, null)],
    rating: 4.5,
    reviews: 1833,
    art: const ProductArtSpec(ArtKind.sneakers, Color(0xFFE6C0B3)),
    colours: const [Fabric.blush, Fabric.white, Fabric.black],
    sizes: _womenShoeSizes,
    garment: const GarmentSpec(GarmentType.sneakers, Fabric.blush),
    description:
        'Light knit runners with a bouncy foam sole. Breathable for the '
        'gym, the treadmill or long walks.',
    highlights: const ['Breathable knit upper', 'Foam midsole', 'Just 220 g'],
    specs: const {'Upper': 'Knit textile', 'Sole': 'EVA foam'},
  ),

  // ── Coats & Jackets ───────────────────────────────────────────────────────
  _product(
    id: 'p120',
    title: "Women's Black Tailored Single-Breasted Blazer",
    brand: 'Maison Sable',
    sub: Subcategory.womenCoats,
    offers: [(Store.trendyol, 229, null), (Store.amazonTr, 249, 299)],
    rating: 4.6,
    reviews: 1290,
    art: const ProductArtSpec(ArtKind.shirt, Color(0xFF262626)),
    colours: const [Fabric.black, Fabric.camel, Fabric.ivory],
    sizes: _apparelSizes,
    garment: const GarmentSpec(GarmentType.blazer, Fabric.black),
    description:
        'A sharp, slightly relaxed blazer with padded shoulders and a '
        'longer length. Over a dress, an abaya or jeans.',
    highlights: const ['Soft padded shoulders', 'Fully lined', 'Longline cut'],
    specs: const {
      'Material': '68% polyester, 30% viscose, 2% elastane',
      'Fit': 'Relaxed',
      'Care': 'Dry clean',
    },
    trending: true,
  ),
  _product(
    id: 'p121',
    title: "Women's Beige Belted Trench Coat",
    brand: 'Halden',
    sub: Subcategory.womenCoats,
    offers: [(Store.amazonTr, 329, null), (Store.trendyol, 309, 369)],
    rating: 4.7,
    reviews: 659,
    art: const ProductArtSpec(
      ArtKind.robe,
      Color(0xFFD8C2A3),
      accent: Color(0xFF6A4A3A),
    ),
    colours: const [Fabric.sand, Fabric.black],
    sizes: _apparelSizes,
    garment: const GarmentSpec(GarmentType.coat, Fabric.sand),
    description:
        'The classic double-breasted trench in water-repellent cotton '
        'gabardine, with a storm flap and a tie belt.',
    highlights: const [
      'Water-repellent cotton',
      'Double-breasted',
      'Tie belt and cuff straps',
    ],
    specs: const {
      'Material': '100% cotton gabardine',
      'Length': 'Knee length',
      'Care': 'Dry clean',
    },
  ),
  _product(
    id: 'p149',
    title: "Women's Light Blue Oversized Denim Jacket",
    brand: 'Indigo Row',
    sub: Subcategory.womenCoats,
    offers: [(Store.shein, 139, null), (Store.trendyol, 159, null)],
    rating: 4.6,
    reviews: 2940,
    art: const ProductArtSpec(ArtKind.shirt, Color(0xFF8FA6C1)),
    colours: const [Fabric.denim, Fabric.black],
    sizes: _apparelSizes,
    garment: const GarmentSpec(
      GarmentType.denimJacket,
      Fabric.lightDenim,
      GarmentPattern.denim,
    ),
    description:
        'A slouchy denim jacket with dropped shoulders and chest pockets. '
        'Throw it over a dress or wear it with matching jeans.',
    highlights: const ['Oversized fit', 'Chest pockets', '100% cotton'],
    specs: const {
      'Material': '100% cotton denim',
      'Fit': 'Oversized',
      'Care': 'Machine wash 30°',
    },
    trending: true,
  ),
  _product(
    id: 'p150',
    title: "Women's Black Faux-Leather Biker Jacket",
    brand: 'Noir Atelier',
    sub: Subcategory.womenCoats,
    offers: [(Store.trendyol, 229, 289), (Store.amazonTr, 249, null)],
    rating: 4.5,
    reviews: 1730,
    art: const ProductArtSpec(
      ArtKind.shirt,
      Color(0xFF262626),
      accent: Color(0xFFC8C8C4),
    ),
    colours: const [Fabric.black, Fabric.cocoa],
    sizes: _apparelSizes,
    garment: const GarmentSpec(GarmentType.leatherJacket, Fabric.black),
    description:
        'A classic biker jacket in soft, supple faux leather with silver '
        'zips and a notched collar.',
    highlights: const ['Soft faux leather', 'Asymmetric zip', 'Fully lined'],
    specs: const {
      'Material': '100% polyurethane, polyester lining',
      'Fit': 'Regular',
      'Care': 'Wipe clean',
    },
  ),
  _product(
    id: 'p151',
    title: "Women's Camel Wool-Blend Longline Coat",
    brand: 'Halden',
    sub: Subcategory.womenCoats,
    offers: [(Store.amazonTr, 399, null)],
    rating: 4.7,
    reviews: 615,
    art: const ProductArtSpec(ArtKind.knit, Color(0xFFB7895D)),
    colours: const [Fabric.camel, Fabric.charcoal],
    sizes: _apparelSizes,
    garment: const GarmentSpec(GarmentType.coat, Fabric.camel),
    description:
        'A tailored longline coat in a warm wool blend, cut roomy enough to '
        'layer over knits for winter travel.',
    highlights: const ['Wool blend', 'Below-knee length', 'Two-button front'],
    specs: const {
      'Material': '60% wool, 40% polyester',
      'Length': '110cm',
      'Care': 'Dry clean',
    },
  ),
  _product(
    id: 'p152',
    title: "Women's Ivory Quilted Puffer Jacket",
    brand: 'Kinetic Studio',
    sub: Subcategory.womenCoats,
    offers: [(Store.shein, 169, null), (Store.trendyol, 189, null)],
    rating: 4.4,
    reviews: 1180,
    art: const ProductArtSpec(ArtKind.knit, Color(0xFFF2EBDD)),
    colours: const [Fabric.ivory, Fabric.black],
    sizes: _apparelSizes,
    garment: const GarmentSpec(GarmentType.coat, Fabric.ivory),
    description:
        'A light, cropped puffer that packs into its own pocket. Warm '
        'enough for a winter trip, easy to carry back home.',
    highlights: const ['Packable', 'Water repellent', 'Recycled fill'],
    specs: const {
      'Material': '100% nylon, recycled polyester fill',
      'Fit': 'Cropped',
      'Care': 'Machine wash cold',
    },
  ),

  // ── Swimwear ──────────────────────────────────────────────────────────────
  _product(
    id: 'p153',
    title: "Women's Black Ruched One-Piece Swimsuit",
    brand: 'Mareva',
    sub: Subcategory.womenSwimwear,
    offers: [(Store.shein, 79, 99), (Store.amazonTr, 95, null)],
    rating: 4.5,
    reviews: 4380,
    art: const ProductArtSpec(ArtKind.dress, Color(0xFF262626)),
    colours: const [Fabric.black, Fabric.emerald, Fabric.burgundy],
    sizes: _apparelSizes,
    description:
        'A flattering one-piece with soft ruching at the waist, removable '
        'cups and chlorine-resistant fabric.',
    highlights: const ['Tummy-control ruching', 'Removable cups', 'UPF 50+'],
    specs: const {
      'Material': '82% recycled nylon, 18% elastane',
      'Lining': 'Fully lined',
      'Care': 'Rinse after swimming',
    },
    trending: true,
  ),
  _product(
    id: 'p154',
    title: "Women's Navy Full-Coverage Modest Swimsuit",
    brand: 'Mareva',
    sub: Subcategory.womenSwimwear,
    offers: [(Store.trendyol, 175, null), (Store.amazonTr, 189, null)],
    rating: 4.7,
    reviews: 2210,
    art: const ProductArtSpec(ArtKind.robe, Color(0xFF2E3B53)),
    colours: const [Fabric.navy, Fabric.black],
    sizes: _apparelSizes,
    description:
        'A three-piece modest swimsuit: long tunic, leggings and a swim cap, '
        'in light quick-dry fabric that never clings.',
    highlights: const ['Tunic, leggings and cap', 'Quick dry', 'UPF 50+'],
    specs: const {
      'Material': '80% polyester, 20% elastane',
      'Pieces': '3',
      'Care': 'Rinse after swimming',
    },
  ),
  _product(
    id: 'p155',
    title: "Women's Emerald Long-Sleeve Rash Guard",
    brand: 'Mareva',
    sub: Subcategory.womenSwimwear,
    offers: [(Store.trendyol, 99, null)],
    rating: 4.5,
    reviews: 870,
    art: const ProductArtSpec(ArtKind.tee, Color(0xFF2F6B55)),
    colours: const [Fabric.emerald, Fabric.navy],
    sizes: _apparelSizes,
    description:
        'Sun protection for snorkelling and paddleboarding, with flat seams '
        'that won’t rub and a half zip.',
    highlights: const ['UPF 50+', 'Flat seams', 'Half zip'],
    specs: const {
      'Material': '85% nylon, 15% elastane',
      'Fit': 'Fitted',
      'Care': 'Rinse after swimming',
    },
  ),
  _product(
    id: 'p156',
    title: "Women's Terracotta Square-Neck One-Piece Swimsuit",
    brand: 'Mareva',
    sub: Subcategory.womenSwimwear,
    offers: [(Store.shein, 69, null)],
    rating: 4.3,
    reviews: 1560,
    art: const ProductArtSpec(ArtKind.dress, Color(0xFFC07052)),
    colours: const [Fabric.terracotta, Fabric.black],
    sizes: _apparelSizes,
    description:
        'A clean square neckline, wide straps and a textured rib in a warm '
        'terracotta that glows on a tan.',
    highlights: const ['Textured rib', 'Wide straps', 'Fully lined'],
    specs: const {
      'Material': '85% polyamide, 15% elastane',
      'Care': 'Rinse after swimming',
    },
  ),
  _product(
    id: 'p157',
    title: "Women's Black High-Waist Swim Skirt",
    brand: 'Mareva',
    sub: Subcategory.womenSwimwear,
    offers: [(Store.shein, 65, null), (Store.amazonTr, 79, null)],
    rating: 4.4,
    reviews: 1090,
    art: const ProductArtSpec(ArtKind.skirt, Color(0xFF262626)),
    colours: const [Fabric.black, Fabric.navy],
    sizes: _apparelSizes,
    garment: const GarmentSpec(GarmentType.miniSkirt, Fabric.black),
    description:
        'A flowing swim skirt with built-in briefs, to pair with any '
        'swimsuit or rash guard for more coverage.',
    highlights: const ['Built-in briefs', 'Quick dry', 'High waist'],
    specs: const {
      'Material': '82% nylon, 18% elastane',
      'Length': '45cm',
      'Care': 'Rinse after swimming',
    },
  ),
  _product(
    id: 'p158',
    title: "Women's White Linen Beach Kaftan Cover-Up",
    brand: 'Lune & Co',
    sub: Subcategory.womenSwimwear,
    offers: [(Store.trendyol, 129, 159), (Store.amazonTr, 145, null)],
    rating: 4.6,
    reviews: 1340,
    art: const ProductArtSpec(ArtKind.robe, Color(0xFFF7F5F0)),
    colours: const [Fabric.white, Fabric.sand],
    sizes: _apparelSizes,
    garment: const GarmentSpec(GarmentType.robe, Fabric.white),
    description:
        'An airy linen kaftan to throw over swimwear on the way to the beach '
        'club, with side slits and a tie waist.',
    highlights: const ['Washed linen', 'Side slits', 'Tie waist'],
    specs: const {
      'Material': '100% linen',
      'Length': '130cm',
      'Care': 'Machine wash cold',
    },
  ),

  // ── Beauty ────────────────────────────────────────────────────────────────
  _product(
    id: 'p136',
    title: 'Matte Liquid Lipstick, Rosewood',
    brand: 'Bloom Beauty',
    sub: Subcategory.womenBeauty,
    offers: [
      (Store.shein, 29, null),
      (Store.trendyol, 35, null),
      (Store.amazonTr, 39, null),
    ],
    rating: 4.5,
    reviews: 4520,
    art: const ProductArtSpec(
      ArtKind.makeup,
      Color(0xFFA0525A),
      accent: Color(0xFF262626),
    ),
    colours: const [Fabric.burgundy, Fabric.blush, Fabric.terracotta],
    sizes: _oneSize,
    description:
        'A weightless liquid lipstick that dries to a soft matte and '
        'lasts through meals. Rosewood flatters every skin tone.',
    highlights: const [
      'Long-wear matte',
      'Transfer resistant',
      'Vegan formula',
    ],
    specs: const {'Size': '5 ml', 'Finish': 'Matte'},
    trending: true,
  ),
  _product(
    id: 'p137',
    title: 'Eyeshadow Palette, 12 Warm Nude Shades',
    brand: 'Bloom Beauty',
    sub: Subcategory.womenBeauty,
    offers: [(Store.amazonTr, 89, 119), (Store.trendyol, 85, null)],
    rating: 4.6,
    reviews: 2380,
    art: const ProductArtSpec(
      ArtKind.makeup,
      Color(0xFFC98A3D),
      accent: Color(0xFF6A4A3A),
    ),
    sizes: _oneSize,
    description:
        'Twelve buttery mattes and shimmers in warm browns, golds and '
        'rose, for soft day looks and smoky evenings.',
    highlights: const ['12 shades', 'Mattes and shimmers', 'Mirror inside'],
    specs: const {'Shades': '12', 'Finish': 'Matte and shimmer'},
  ),
  _product(
    id: 'p139',
    title: 'Rose Hydrating Face Cream, 50ml',
    brand: 'Bloom Beauty',
    sub: Subcategory.womenBeauty,
    offers: [(Store.amazonTr, 95, null), (Store.shein, 79, null)],
    rating: 4.5,
    reviews: 1675,
    art: const ProductArtSpec(
      ArtKind.serum,
      Color(0xFFE6C0B3),
      accent: Color(0xFFF7F5F0),
    ),
    sizes: _oneSize,
    description:
        'A rich but fast-absorbing cream with rose water, squalane and '
        'ceramides. Soothes skin dried out by air conditioning.',
    highlights: const [
      'Rose water and ceramides',
      'Non-greasy',
      'For dry skin',
    ],
    specs: const {'Size': '50 ml', 'Skin type': 'Dry, normal'},
  ),
  _product(
    id: 'p23',
    title: 'Vitamin C Brightening Face Serum, 30ml',
    brand: 'Saba Skin',
    sub: Subcategory.womenBeauty,
    offers: [
      (Store.shein, 69, null),
      (Store.amazonTr, 79, null),
      (Store.trendyol, 74, null),
    ],
    rating: 4.4,
    reviews: 2650,
    art: const ProductArtSpec(
      ArtKind.serum,
      Color(0xFFC98A3D),
      accent: Color(0xFF262626),
    ),
    colours: const [Fabric.amber],
    sizes: const ['30ml'],
    description: '15% vitamin C with ferulic acid for brighter, even skin.',
    highlights: const ['15% vitamin C', 'Fragrance free', 'Vegan'],
    specs: const {'Size': '30ml', 'Skin type': 'All', 'Use': 'Morning'},
    trending: true,
  ),
  _product(
    id: 'p81',
    title: 'Niacinamide 10% Pore-Refining Face Serum, 30ml',
    brand: 'Kaia',
    sub: Subcategory.womenBeauty,
    offers: [(Store.amazonTr, 59, null), (Store.trendyol, 55, null)],
    rating: 4.5,
    reviews: 5260,
    art: const ProductArtSpec(
      ArtKind.serum,
      Color(0xFFEDE3D1),
      accent: Color(0xFFF7F5F0),
    ),
    sizes: _oneSize,
    description:
        'A light serum with 10% niacinamide and zinc to calm oil and '
        'refine the look of pores.',
    highlights: const [
      '10% niacinamide + 1% zinc',
      'For oily and combination skin',
      'Fragrance-free',
    ],
    specs: const {'Size': '30ml', 'Skin type': 'Oily, combination'},
  ),
  _product(
    id: 'p159',
    title: 'Lengthening Volume Mascara, Black',
    brand: 'Bloom Beauty',
    sub: Subcategory.womenBeauty,
    offers: [(Store.shein, 35, 45), (Store.amazonTr, 45, null)],
    rating: 4.5,
    reviews: 6120,
    art: const ProductArtSpec(
      ArtKind.makeup,
      Color(0xFF262626),
      accent: Color(0xFFC9A25C),
    ),
    sizes: _oneSize,
    description:
        'A curved brush that lifts and separates every lash, in a smudge-'
        'proof formula that lasts through humid days.',
    highlights: const ['Smudge proof', 'Lengthening and volume', 'Vegan'],
    specs: const {'Size': '10 ml', 'Shade': 'Black'},
    trending: true,
  ),
];
