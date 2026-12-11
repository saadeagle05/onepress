part of 'mock_catalog.dart';

/// The Men section: 6 best-selling products per subcategory.
final List<Product> _men = [
  // ── Jeans ─────────────────────────────────────────────────────────────────
  _product(
    id: 'p70',
    title: "Men's Slim-Fit Dark Blue Stretch Jeans",
    brand: 'Field Studio',
    sub: Subcategory.menJeans,
    offers: [
      (Store.amazonTr, 159, 199),
      (Store.trendyol, 149, null),
      (Store.shein, 109, null),
    ],
    rating: 4.5,
    reviews: 3655,
    art: const ProductArtSpec(ArtKind.trousers, Color(0xFF2E3B53)),
    colours: const [Fabric.navy, Fabric.black, Fabric.denim],
    sizes: _apparelSizes,
    garment: const GarmentSpec(
      GarmentType.skinnyJeans,
      Fabric.navy,
      GarmentPattern.denim,
    ),
    description:
        'Dark-wash slim jeans with stretch for comfort. Smart enough '
        'for dinner, tough enough for every day.',
    highlights: const [
      'Comfort stretch denim',
      'Slim tapered leg',
      'Five pockets',
    ],
    specs: const {
      'Material': '98% cotton, 2% elastane',
      'Fit': 'Slim',
      'Care': 'Machine wash 30°',
    },
    trending: true,
  ),
  _product(
    id: 'p160',
    title: "Men's Light-Wash Straight-Leg Jeans",
    brand: 'Indigo Row',
    sub: Subcategory.menJeans,
    offers: [(Store.trendyol, 149, null), (Store.amazonTr, 159, null)],
    rating: 4.6,
    reviews: 4470,
    art: const ProductArtSpec(ArtKind.trousers, Color(0xFF8FA6C1)),
    colours: const [Fabric.denim, Fabric.navy],
    sizes: _menJeanSizes,
    garment: const GarmentSpec(
      GarmentType.straightJeans,
      Fabric.lightDenim,
      GarmentPattern.denim,
    ),
    description:
        'Straight through the hip and leg, in a sun-faded light wash with a '
        'touch of stretch for all-day comfort.',
    highlights: const ['Straight fit', 'Comfort stretch', 'Five pockets'],
    specs: const {
      'Material': '98% cotton, 2% elastane',
      'Fit': 'Straight',
      'Care': 'Machine wash 30°',
    },
    trending: true,
  ),
  _product(
    id: 'p161',
    title: "Men's Black Slim Tapered Jeans",
    brand: 'Field Studio',
    sub: Subcategory.menJeans,
    offers: [(Store.shein, 99, 129), (Store.trendyol, 119, null)],
    rating: 4.4,
    reviews: 3290,
    art: const ProductArtSpec(ArtKind.trousers, Color(0xFF262626)),
    colours: const [Fabric.black, Fabric.charcoal],
    sizes: _menJeanSizes,
    garment: const GarmentSpec(
      GarmentType.skinnyJeans,
      Fabric.black,
      GarmentPattern.denim,
    ),
    description:
        'Slim through the thigh and tapered to the ankle, in a deep black '
        'that stays dark wash after wash.',
    highlights: const ['Slim tapered fit', 'Fade resistant', 'Stretch denim'],
    specs: const {
      'Material': '97% cotton, 3% elastane',
      'Fit': 'Slim tapered',
      'Care': 'Wash inside out, cold',
    },
  ),
  _product(
    id: 'p162',
    title: "Men's Mid-Blue Relaxed-Fit Jeans",
    brand: 'Indigo Row',
    sub: Subcategory.menJeans,
    offers: [(Store.amazonTr, 169, null)],
    rating: 4.5,
    reviews: 1180,
    art: const ProductArtSpec(ArtKind.trousers, Color(0xFF5E7491)),
    colours: const [Fabric.denim],
    sizes: _menJeanSizes,
    garment: const GarmentSpec(
      GarmentType.straightJeans,
      Fabric.denim,
      GarmentPattern.denim,
    ),
    description:
        'A roomy, easy fit with a slightly wider leg, in a classic mid-blue '
        'wash. Made for long days on your feet.',
    highlights: const ['Relaxed fit', 'Rigid cotton denim', 'Classic wash'],
    specs: const {
      'Material': '100% cotton',
      'Fit': 'Relaxed',
      'Care': 'Machine wash 30°',
    },
  ),
  _product(
    id: 'p163',
    title: "Men's Grey Washed Skinny Jeans",
    brand: 'Kaia',
    sub: Subcategory.menJeans,
    offers: [(Store.shein, 95, null), (Store.trendyol, 109, null)],
    rating: 4.3,
    reviews: 1640,
    art: const ProductArtSpec(ArtKind.trousers, Color(0xFF6F7278)),
    colours: const [Fabric.charcoal, Fabric.black],
    sizes: _menJeanSizes,
    garment: const GarmentSpec(
      GarmentType.skinnyJeans,
      Fabric.heather,
      GarmentPattern.denim,
    ),
    description:
        'Skinny jeans in a washed grey with plenty of stretch, sharp with '
        'a plain white tee.',
    highlights: const ['Skinny fit', 'High stretch', 'Washed grey'],
    specs: const {
      'Material': '92% cotton, 6% polyester, 2% elastane',
      'Fit': 'Skinny',
      'Care': 'Machine wash cold',
    },
  ),
  _product(
    id: 'p164',
    title: "Men's Dark Indigo Selvedge Jeans",
    brand: 'Halden',
    sub: Subcategory.menJeans,
    offers: [(Store.amazonTr, 289, 349)],
    rating: 4.8,
    reviews: 512,
    art: const ProductArtSpec(ArtKind.trousers, Color(0xFF2E3B53)),
    colours: const [Fabric.navy],
    sizes: _menJeanSizes,
    garment: const GarmentSpec(
      GarmentType.straightJeans,
      Fabric.navy,
      GarmentPattern.denim,
    ),
    description:
        'Raw Japanese selvedge denim that fades to your own shape. A jean '
        'to wear for years.',
    highlights: const ['Japanese selvedge', 'Raw, unwashed', 'Copper rivets'],
    specs: const {
      'Material': '100% cotton, 14oz',
      'Fit': 'Slim straight',
      'Care': 'Wash rarely, cold',
    },
  ),

  // ── Shirts & Tees ─────────────────────────────────────────────────────────
  _product(
    id: 'p02',
    title: "Unisex White Organic Cotton T-Shirt",
    brand: 'Kaia',
    sub: Subcategory.menShirts,
    gender: Gender.unisex,
    offers: [
      (Store.shein, 49, null),
      (Store.trendyol, 55, null),
      (Store.amazonTr, 59, null),
    ],
    rating: 4.4,
    reviews: 2310,
    art: const ProductArtSpec(ArtKind.tee, Color(0xFFF7F5F0)),
    colours: const [Fabric.white, Fabric.black, Fabric.sand],
    sizes: _apparelSizes,
    garment: const GarmentSpec(GarmentType.tshirt, Fabric.white),
    description:
        'The everyday tee, in heavyweight organic cotton that keeps its '
        'shape wash after wash.',
    highlights: const [
      '220gsm organic cotton',
      'Ribbed crew neck',
      'Pre-shrunk',
    ],
    specs: const {
      'Material': '100% organic cotton',
      'Weight': '220gsm',
      'Fit': 'Regular',
      'Care': 'Machine wash 30°',
    },
    trending: true,
    // Outfit Builder layer (example of the explicit format; the
    // placeholder picture is in assets/model_placeholder/).
    layer: GarmentSlot.top,
    layerImage: const {ModelFigure.woman: 'woman/pieces/p02.webp'},
  ),
  _product(
    id: 'p04',
    title: "Men's Blue Chambray Utility Shirt",
    brand: 'Field Studio',
    sub: Subcategory.menShirts,
    offers: [(Store.trendyol, 159, 199), (Store.amazonTr, 172, null)],
    rating: 4.3,
    reviews: 391,
    art: const ProductArtSpec(ArtKind.shirt, Color(0xFF5E7491)),
    colours: const [Fabric.denim, Fabric.white],
    sizes: _apparelSizes,
    garment: const GarmentSpec(
      GarmentType.shirt,
      Fabric.denim,
      GarmentPattern.denim,
    ),
    description:
        'Lightweight chambray with a chest pocket and button cuffs. Wear it '
        'buttoned for work or open over a tee at the weekend.',
    highlights: const ['Lightweight chambray', 'Chest pocket', 'Curved hem'],
    specs: const {
      'Material': '100% cotton',
      'Fit': 'Regular',
      'Care': 'Machine wash 30°',
    },
    dealIn: const Duration(hours: 5, minutes: 20),
  ),
  _product(
    id: 'p37',
    title: "Men's White Cotton Oxford Button-Down Shirt",
    brand: 'Halden',
    sub: Subcategory.menShirts,
    offers: [(Store.amazonTr, 159, null), (Store.trendyol, 149, 189)],
    rating: 4.6,
    reviews: 1547,
    art: const ProductArtSpec(ArtKind.shirt, Color(0xFFDCE3EC)),
    colours: const [Fabric.white, Fabric.denim],
    sizes: _apparelSizes,
    garment: GarmentSpec(
      GarmentType.shirt,
      NamedColour('Light blue', Color(0xFFDCE3EC)),
      GarmentPattern.stripes,
    ),
    description:
        'A crisp cotton Oxford with a button-down collar. Smart with '
        'chinos, easy with jeans.',
    highlights: const ['100% cotton Oxford', 'Button-down collar', 'Slim fit'],
    specs: const {
      'Material': '100% cotton',
      'Fit': 'Slim',
      'Care': 'Machine wash 40°',
    },
    trending: true,
  ),
  _product(
    id: 'p39',
    title: "Men's Black Heavyweight Cotton T-Shirt",
    brand: 'Kaia',
    sub: Subcategory.menShirts,
    offers: [(Store.shein, 45, null), (Store.trendyol, 52, null)],
    rating: 4.4,
    reviews: 2876,
    art: const ProductArtSpec(ArtKind.tee, Color(0xFF262626)),
    colours: const [Fabric.black, Fabric.charcoal],
    sizes: _apparelSizes,
    garment: const GarmentSpec(GarmentType.tshirt, Fabric.black),
    description: 'A boxy 260gsm tee that holds its shape all day.',
    highlights: const ['260gsm cotton', 'Boxy fit', 'Dropped shoulder'],
    specs: const {'Material': '100% cotton', 'Weight': '260gsm'},
  ),
  _product(
    id: 'p65',
    title: "Men's Navy Piqué Cotton Polo Shirt",
    brand: 'Basalt',
    sub: Subcategory.menShirts,
    offers: [
      (Store.amazonTr, 99, 129),
      (Store.trendyol, 89, null),
      (Store.shein, 65, null),
    ],
    rating: 4.6,
    reviews: 3980,
    art: const ProductArtSpec(ArtKind.tee, Color(0xFF2E3B53)),
    colours: const [Fabric.navy, Fabric.white, Fabric.olive],
    sizes: _apparelSizes,
    garment: const GarmentSpec(GarmentType.polo, Fabric.navy),
    description:
        'The classic polo in breathable cotton piqué with a '
        'two-button placket. Smart enough for the office, easy for '
        'the weekend.',
    highlights: const ['Cotton piqué', 'Two-button placket', 'Ribbed collar'],
    specs: const {
      'Material': '100% cotton',
      'Fit': 'Regular',
      'Care': 'Machine wash 30°',
    },
    trending: true,
  ),
  _product(
    id: 'p66',
    title: "Men's White Linen Long-Sleeve Shirt",
    brand: 'Atelier Nord',
    sub: Subcategory.menShirts,
    offers: [(Store.trendyol, 149, null), (Store.amazonTr, 169, 199)],
    rating: 4.5,
    reviews: 1675,
    art: const ProductArtSpec(ArtKind.shirt, Color(0xFFF7F5F0)),
    colours: const [Fabric.white, Fabric.sand, Fabric.sage],
    sizes: _apparelSizes,
    garment: const GarmentSpec(GarmentType.shirt, Fabric.white),
    description:
        'A light linen shirt that stays cool in the heat. Wear it '
        'buttoned up or open over a tee.',
    highlights: const ['100% linen', 'Regular fit', 'Curved hem'],
    specs: const {
      'Material': '100% linen',
      'Fit': 'Regular',
      'Care': 'Machine wash cold',
    },
    trending: true,
  ),

  // ── Overshirts ────────────────────────────────────────────────────────────
  _product(
    id: 'p67',
    title: "Men's Olive Cotton Twill Overshirt",
    brand: 'Field Studio',
    sub: Subcategory.menOvershirts,
    offers: [(Store.trendyol, 169, null), (Store.amazonTr, 185, null)],
    rating: 4.4,
    reviews: 612,
    art: const ProductArtSpec(ArtKind.shirt, Color(0xFF6D6E48)),
    colours: const [Fabric.olive, Fabric.navy],
    sizes: _apparelSizes,
    garment: const GarmentSpec(GarmentType.overshirt, Fabric.olive),
    description:
        'A heavier cotton overshirt with two chest pockets. Wear it '
        'as a light jacket on cooler evenings.',
    highlights: const [
      'Heavy cotton twill',
      'Two chest pockets',
      'Snap buttons',
    ],
    specs: const {
      'Material': '100% cotton',
      'Fit': 'Relaxed',
      'Care': 'Machine wash 30°',
    },
  ),
  _product(
    id: 'p165',
    title: "Men's Navy Wool-Blend Overshirt",
    brand: 'Halden',
    sub: Subcategory.menOvershirts,
    offers: [(Store.amazonTr, 229, 279), (Store.trendyol, 239, null)],
    rating: 4.7,
    reviews: 1820,
    art: const ProductArtSpec(ArtKind.shirt, Color(0xFF2E3B53)),
    colours: const [Fabric.navy, Fabric.charcoal],
    sizes: _apparelSizes,
    garment: const GarmentSpec(GarmentType.overshirt, Fabric.navy),
    description:
        'A brushed wool-blend overshirt with two flap pockets. Wear it as a '
        'light jacket over a tee on cooler evenings.',
    highlights: const ['Wool blend', 'Flap pockets', 'Snap buttons'],
    specs: const {
      'Material': '50% wool, 50% polyester',
      'Fit': 'Regular',
      'Care': 'Dry clean',
    },
    trending: true,
  ),
  _product(
    id: 'p166',
    title: "Men's Camel Corduroy Overshirt",
    brand: 'Field Studio',
    sub: Subcategory.menOvershirts,
    offers: [(Store.trendyol, 179, null)],
    rating: 4.5,
    reviews: 960,
    art: const ProductArtSpec(ArtKind.shirt, Color(0xFFB7895D)),
    colours: const [Fabric.camel, Fabric.olive],
    sizes: _apparelSizes,
    garment: const GarmentSpec(GarmentType.overshirt, Fabric.camel),
    description:
        'Soft needle-cord cotton in warm camel, cut boxy with chest pockets '
        'to layer over a tee or a knit.',
    highlights: const ['Needle cord', 'Chest pockets', 'Boxy fit'],
    specs: const {
      'Material': '100% cotton corduroy',
      'Fit': 'Relaxed',
      'Care': 'Machine wash 30°',
    },
  ),
  _product(
    id: 'p167',
    title: "Men's Black Quilted Overshirt",
    brand: 'Kaia',
    sub: Subcategory.menOvershirts,
    offers: [(Store.shein, 119, null), (Store.amazonTr, 139, null)],
    rating: 4.4,
    reviews: 1310,
    art: const ProductArtSpec(ArtKind.shirt, Color(0xFF262626)),
    colours: const [Fabric.black, Fabric.olive],
    sizes: _apparelSizes,
    garment: const GarmentSpec(GarmentType.overshirt, Fabric.black),
    description:
        'A lightly padded, diamond-quilted overshirt that is warmer than a '
        'shirt and lighter than a jacket.',
    highlights: const ['Light padding', 'Diamond quilting', 'Press studs'],
    specs: const {
      'Material': '100% nylon, polyester fill',
      'Fit': 'Regular',
      'Care': 'Machine wash cold',
    },
  ),
  _product(
    id: 'p168',
    title: "Men's Stone Cotton Twill Overshirt",
    brand: 'Field Studio',
    sub: Subcategory.menOvershirts,
    offers: [(Store.amazonTr, 159, null)],
    rating: 4.5,
    reviews: 740,
    art: const ProductArtSpec(ArtKind.shirt, Color(0xFFCDC3B2)),
    colours: const [Fabric.stone, Fabric.navy],
    sizes: _apparelSizes,
    garment: const GarmentSpec(GarmentType.overshirt, Fabric.stone),
    description:
        'Heavy cotton twill in a light stone shade, garment-dyed for a worn-'
        'in look from the first day.',
    highlights: const ['Garment dyed', 'Heavy twill', 'Two chest pockets'],
    specs: const {
      'Material': '100% cotton twill',
      'Fit': 'Regular',
      'Care': 'Machine wash 30°',
    },
  ),
  _product(
    id: 'p169',
    title: "Men's Green Check Flannel Overshirt",
    brand: 'Halden',
    sub: Subcategory.menOvershirts,
    offers: [(Store.trendyol, 149, 189), (Store.shein, 155, null)],
    rating: 4.6,
    reviews: 1050,
    art: const ProductArtSpec(ArtKind.shirt, Color(0xFF9AA58B)),
    colours: const [Fabric.sage, Fabric.rust],
    sizes: _apparelSizes,
    garment: const GarmentSpec(
      GarmentType.overshirt,
      Fabric.sage,
      GarmentPattern.check,
    ),
    description:
        'A brushed flannel check that is soft from the first wear. Button it '
        'up or wear it open as a layer.',
    highlights: const ['Brushed flannel', 'Classic check', 'Curved hem'],
    specs: const {
      'Material': '100% cotton flannel',
      'Fit': 'Regular',
      'Care': 'Machine wash 30°',
    },
  ),

  // ── Sportswear ────────────────────────────────────────────────────────────
  _product(
    id: 'p68',
    title: "Men's Black Quick-Dry Gym T-Shirt",
    brand: 'Basalt',
    sub: Subcategory.menSportswear,
    offers: [
      (Store.amazonTr, 59, null),
      (Store.shein, 35, null),
      (Store.trendyol, 45, null),
    ],
    rating: 4.5,
    reviews: 4412,
    art: const ProductArtSpec(ArtKind.tee, Color(0xFF262626)),
    colours: const [Fabric.black, Fabric.charcoal, Fabric.navy],
    sizes: _apparelSizes,
    garment: const GarmentSpec(GarmentType.tshirt, Fabric.black),
    description:
        'A light, quick-drying training tee that wicks sweat. For the '
        'gym, running and football.',
    highlights: const ['Quick-dry fabric', 'Mesh back panel', 'Anti-odour'],
    specs: const {
      'Material': '100% polyester',
      'Fit': 'Athletic',
      'Care': 'Machine wash cold',
    },
  ),
  _product(
    id: 'p71',
    title: "Men's Black Jogger Track Pants",
    brand: 'Basalt',
    sub: Subcategory.menSportswear,
    offers: [(Store.amazonTr, 89, null), (Store.shein, 55, null)],
    rating: 4.4,
    reviews: 2190,
    art: const ProductArtSpec(ArtKind.trousers, Color(0xFF262626)),
    colours: const [Fabric.black, Fabric.charcoal],
    sizes: _apparelSizes,
    garment: const GarmentSpec(GarmentType.joggers, Fabric.black),
    description:
        'Tapered joggers with cuffed ankles, zip pockets and a '
        'drawstring waist. For training or relaxing.',
    highlights: const ['Zip side pockets', 'Cuffed ankles', 'Drawstring waist'],
    specs: const {
      'Material': '90% polyester, 10% elastane',
      'Fit': 'Tapered',
      'Care': 'Machine wash cold',
    },
  ),
  _product(
    id: 'p69',
    title: "Men's Charcoal Cotton Crew-Neck Sweatshirt",
    brand: 'Kaia',
    sub: Subcategory.menSportswear,
    offers: [(Store.shein, 69, null), (Store.trendyol, 85, null)],
    rating: 4.4,
    reviews: 1530,
    art: const ProductArtSpec(ArtKind.knit, Color(0xFF3A3B3A)),
    colours: const [Fabric.charcoal, Fabric.navy, Fabric.sand],
    sizes: _apparelSizes,
    garment: const GarmentSpec(GarmentType.sweater, Fabric.charcoal),
    description:
        'A soft brushed-fleece sweatshirt for air-conditioned '
        'offices, flights and winter nights.',
    highlights: const [
      'Brushed fleece inside',
      'Ribbed cuffs and hem',
      'Regular fit',
    ],
    specs: const {
      'Material': '80% cotton, 20% polyester',
      'Fit': 'Regular',
      'Care': 'Machine wash 30°',
    },
  ),
  _product(
    id: 'p170',
    title: "Men's Black Training Shorts with Zip Pockets",
    brand: 'Pulse Active',
    sub: Subcategory.menSportswear,
    offers: [(Store.shein, 55, null), (Store.amazonTr, 69, null)],
    rating: 4.5,
    reviews: 3560,
    art: const ProductArtSpec(ArtKind.shorts, Color(0xFF262626)),
    colours: const [Fabric.black, Fabric.navy, Fabric.charcoal],
    sizes: _apparelSizes,
    garment: const GarmentSpec(GarmentType.shorts, Fabric.black),
    description:
        'Light, stretchy training shorts with two zip pockets so your phone '
        'stays put on the treadmill.',
    highlights: const ['Zip pockets', 'Four-way stretch', 'Quick dry'],
    specs: const {
      'Material': '90% polyester, 10% elastane',
      'Inseam': '18cm',
      'Care': 'Machine wash cold',
    },
  ),
  _product(
    id: 'p171',
    title: "Men's Navy Full-Zip Track Jacket",
    brand: 'Kinetic Studio',
    sub: Subcategory.menSportswear,
    offers: [(Store.amazonTr, 179, 219), (Store.trendyol, 189, null)],
    rating: 4.6,
    reviews: 1890,
    art: const ProductArtSpec(ArtKind.knit, Color(0xFF2E3B53)),
    colours: const [Fabric.navy, Fabric.black],
    sizes: _apparelSizes,
    garment: const GarmentSpec(GarmentType.trackJacket, Fabric.navy),
    description:
        'A retro track jacket in smooth tricot with contrast piping, a stand '
        'collar and zip pockets.',
    highlights: const ['Smooth tricot', 'Zip pockets', 'Stand collar'],
    specs: const {
      'Material': '100% recycled polyester',
      'Fit': 'Regular',
      'Care': 'Machine wash 30°',
    },
    trending: true,
  ),
  _product(
    id: 'p172',
    title: "Unisex Grey Fleece Training Hoodie",
    brand: 'Pulse Active',
    sub: Subcategory.menSportswear,
    gender: Gender.unisex,
    offers: [(Store.shein, 119, null), (Store.trendyol, 139, null)],
    rating: 4.5,
    reviews: 2470,
    art: const ProductArtSpec(ArtKind.knit, Color(0xFF6F7278)),
    colours: const [Fabric.charcoal, Fabric.black],
    sizes: _apparelSizes,
    garment: const GarmentSpec(GarmentType.hoodie, Fabric.heather),
    description:
        'A brushed-back fleece hoodie for warm-ups and early runs, with a '
        'kangaroo pocket and a lined hood.',
    highlights: const ['Brushed fleece', 'Lined hood', 'Kangaroo pocket'],
    specs: const {
      'Material': '80% cotton, 20% polyester',
      'Fit': 'Regular',
      'Care': 'Machine wash 30°',
    },
  ),

  // ── Shoes ─────────────────────────────────────────────────────────────────
  _product(
    id: 'p10',
    title: "Men's Black Leather Chelsea Boots",
    brand: 'Basalt',
    sub: Subcategory.menShoes,
    offers: [(Store.amazonTr, 459, 549)],
    rating: 4.7,
    reviews: 912,
    art: const ProductArtSpec(ArtKind.boots, Color(0xFF262626)),
    colours: const [Fabric.black, Fabric.cocoa],
    sizes: _shoeSizes,
    garment: const GarmentSpec(GarmentType.boots, Fabric.black),
    description:
        'Classic Chelsea boots in polished leather with elastic side panels '
        'and a low stacked heel.',
    highlights: const ['Polished leather', 'Elastic gussets', 'Pull tab'],
    specs: const {'Upper': 'Leather', 'Heel': '3cm', 'Sole': 'Rubber'},
    dealIn: const Duration(hours: 5, minutes: 20),
  ),
  _product(
    id: 'p11',
    title: "Unisex Sand Suede Runner Sneakers",
    brand: 'Saba',
    sub: Subcategory.menShoes,
    gender: Gender.unisex,
    offers: [(Store.shein, 189, null), (Store.trendyol, 209, null)],
    rating: 4.3,
    reviews: 455,
    art: const ProductArtSpec(ArtKind.sneakers, Color(0xFFD8C2A3)),
    colours: const [Fabric.sand, Fabric.sage],
    sizes: _shoeSizes,
    garment: const GarmentSpec(GarmentType.sneakers, Fabric.sand),
    description:
        'Retro runners in soft suede and mesh with a cushioned gum sole.',
    highlights: const ['Suede and mesh', 'Gum sole', 'Padded collar'],
    specs: const {
      'Upper': 'Suede, mesh',
      'Sole': 'Rubber',
      'Fit': 'Runs small',
    },
  ),
  _product(
    id: 'p42',
    title: "Men's White Leather Low-Top Sneakers",
    brand: 'Oro',
    sub: Subcategory.menShoes,
    offers: [(Store.amazonTr, 329, null), (Store.trendyol, 309, 369)],
    rating: 4.7,
    reviews: 2215,
    art: const ProductArtSpec(ArtKind.sneakers, Color(0xFFF7F5F0)),
    colours: const [Fabric.white],
    sizes: _shoeSizes,
    garment: const GarmentSpec(GarmentType.sneakers, Fabric.white),
    description:
        'Minimal low-top sneakers in smooth leather on a stitched '
        'rubber cupsole.',
    highlights: const ['Full-grain leather', 'Stitched cupsole'],
    specs: const {'Upper': 'Leather', 'Sole': 'Rubber'},
    trending: true,
  ),
  _product(
    id: 'p43',
    title: "Men's Camel Suede Desert Boots",
    brand: 'Halden',
    sub: Subcategory.menShoes,
    offers: [(Store.amazonTr, 389, null)],
    rating: 4.5,
    reviews: 503,
    art: const ProductArtSpec(ArtKind.boots, Color(0xFFB7895D)),
    colours: const [Fabric.camel, Fabric.cocoa],
    sizes: _shoeSizes,
    garment: const GarmentSpec(GarmentType.boots, Fabric.camel),
    description: 'Soft suede desert boots on a light crepe sole.',
    highlights: const ['Suede upper', 'Crepe sole', 'Two-eyelet lacing'],
    specs: const {'Upper': 'Suede', 'Sole': 'Crepe'},
  ),
  _product(
    id: 'p73',
    title: "Unisex Black Breathable Mesh Running Sneakers",
    brand: 'Oro',
    sub: Subcategory.menShoes,
    gender: Gender.unisex,
    offers: [
      (Store.amazonTr, 249, 299),
      (Store.trendyol, 229, null),
      (Store.shein, 149, null),
    ],
    rating: 4.6,
    reviews: 3871,
    art: const ProductArtSpec(ArtKind.sneakers, Color(0xFF262626)),
    colours: const [Fabric.black, Fabric.white, Fabric.navy],
    sizes: _shoeSizes,
    garment: const GarmentSpec(GarmentType.sneakers, Fabric.black),
    description:
        'Light running shoes with a breathable knit upper and a '
        'cushioned foam sole. Good for gym, walking and everyday.',
    highlights: const [
      'Breathable knit upper',
      'Cushioned foam sole',
      'Light, 260g',
    ],
    specs: const {
      'Upper': 'Knit mesh',
      'Sole': 'EVA foam and rubber',
      'Weight': '260g',
    },
    trending: true,
  ),
  _product(
    id: 'p173',
    title: "Unisex White Canvas Low-Top Sneakers",
    brand: 'Kaia',
    sub: Subcategory.menShoes,
    gender: Gender.unisex,
    offers: [(Store.shein, 89, null), (Store.trendyol, 99, null)],
    rating: 4.4,
    reviews: 3980,
    art: const ProductArtSpec(ArtKind.sneakers, Color(0xFFF7F5F0)),
    colours: const [Fabric.white, Fabric.black, Fabric.navy],
    sizes: _shoeSizes,
    garment: const GarmentSpec(GarmentType.sneakers, Fabric.white),
    description:
        'The classic canvas sneaker with a vulcanised rubber sole. Light, '
        'breathable and easy to throw in the wash.',
    highlights: const ['Cotton canvas', 'Vulcanised sole', 'Cushioned insole'],
    specs: const {
      'Upper': 'Cotton canvas',
      'Sole': 'Rubber',
      'Care': 'Machine wash cold',
    },
  ),

  // ── Watches ───────────────────────────────────────────────────────────────
  _product(
    id: 'p35',
    title: "Men's Classic Leather Watch",
    brand: 'Basalt',
    sub: Subcategory.menWatches,
    offers: [(Store.amazonTr, 549, null), (Store.trendyol, 569, null)],
    rating: 4.7,
    reviews: 389,
    art: const ProductArtSpec(
      ArtKind.watch,
      Color(0xFF6A4A3A),
      accent: Color(0xFFC9A25C),
    ),
    colours: const [Fabric.cocoa, Fabric.black],
    sizes: _oneSize,
    garment: const GarmentSpec(GarmentType.watch, Fabric.cocoa),
    description:
        'A clean white dial in a 40mm gold-tone case on brown '
        'Italian leather. Made for suits and weddings.',
    highlights: const ['Italian leather', 'Date window', 'Sapphire crystal'],
    specs: const {
      'Case': '40mm, gold-tone steel',
      'Movement': 'Quartz',
      'Strap': 'Leather, 20mm',
    },
  ),
  _product(
    id: 'p31',
    title: "Men's Steel Diver Watch, 200m Water-Resistant",
    brand: 'Tidewell',
    sub: Subcategory.menWatches,
    offers: [(Store.amazonTr, 899, 1049), (Store.trendyol, 929, null)],
    rating: 4.8,
    reviews: 1184,
    art: const ProductArtSpec(
      ArtKind.watch,
      Color(0xFF2E3B53),
      accent: Color(0xFFC8C8C4),
    ),
    colours: const [Fabric.navy, Fabric.black],
    sizes: _oneSize,
    garment: const GarmentSpec(GarmentType.watch, Fabric.silver),
    description:
        'A 42mm automatic diver with a unidirectional bezel and a '
        'brushed steel bracelet. Made for the beach and the office.',
    highlights: const [
      'Automatic movement',
      '200m water resistant',
      'Lume hands and markers',
    ],
    specs: const {
      'Case': '42mm stainless steel',
      'Movement': 'Automatic',
      'Water resistance': '200m',
    },
    trending: true,
  ),
  _product(
    id: 'p32',
    title: "Men's Black Chronograph Watch",
    brand: 'Oro',
    sub: Subcategory.menWatches,
    offers: [(Store.amazonTr, 749, null), (Store.shein, 699, null)],
    rating: 4.5,
    reviews: 671,
    art: const ProductArtSpec(
      ArtKind.watch,
      Color(0xFF262626),
      accent: Color(0xFF3A3B3A),
    ),
    colours: const [Fabric.black, Fabric.charcoal],
    sizes: _oneSize,
    garment: const GarmentSpec(GarmentType.watch, Fabric.black),
    description:
        'An all-black 41mm chronograph with three sub-dials and a matte '
        'rubber strap.',
    highlights: const ['Chronograph', 'Matte black case', 'Rubber strap'],
    specs: const {
      'Case': '41mm, black IP steel',
      'Movement': 'Quartz chronograph',
      'Strap': 'Rubber, 22mm',
    },
  ),
  _product(
    id: 'p34',
    title: "Men's Olive Canvas-Strap Field Watch",
    brand: 'Field Studio',
    sub: Subcategory.menWatches,
    offers: [(Store.amazonTr, 389, null)],
    rating: 4.6,
    reviews: 457,
    art: const ProductArtSpec(
      ArtKind.watch,
      Color(0xFF6D6E48),
      accent: Color(0xFFC8C8C4),
    ),
    colours: const [Fabric.olive, Fabric.sand],
    sizes: _oneSize,
    garment: const GarmentSpec(GarmentType.watch, Fabric.olive),
    description:
        'A rugged 38mm field watch with a clear 24-hour dial and a '
        'canvas strap.',
    highlights: const ['24-hour dial', 'Canvas strap', '10 ATM'],
    specs: const {
      'Case': '38mm brushed steel',
      'Movement': 'Quartz',
      'Strap': 'Canvas, 20mm',
    },
  ),
  _product(
    id: 'p15',
    title: "Men's Minimal Silver Steel Watch",
    brand: 'Oro',
    sub: Subcategory.menWatches,
    offers: [(Store.amazonTr, 649, null)],
    rating: 4.6,
    reviews: 540,
    art: const ProductArtSpec(
      ArtKind.watch,
      Color(0xFF262626),
      accent: Color(0xFFC8C8C4),
    ),
    colours: const [Fabric.black, Fabric.cocoa],
    sizes: _oneSize,
    garment: const GarmentSpec(GarmentType.watch, Fabric.silver),
    description:
        'A 38mm steel case, sapphire crystal and a soft leather strap. '
        'Nothing you don’t need.',
    highlights: const [
      'Sapphire crystal',
      '5 ATM water resistant',
      'Quick-release strap',
    ],
    specs: const {
      'Case': '38mm stainless steel',
      'Movement': 'Quartz',
      'Strap': 'Leather, 20mm',
    },
  ),
  _product(
    id: 'p84',
    title: "Men's Black Silicone Sports Watch, Digital",
    brand: 'Basalt',
    sub: Subcategory.menWatches,
    offers: [(Store.amazonTr, 119, null), (Store.trendyol, 109, null)],
    rating: 4.4,
    reviews: 2478,
    art: const ProductArtSpec(
      ArtKind.watch,
      Color(0xFF262626),
      accent: Color(0xFF3A3B3A),
    ),
    colours: const [Fabric.black, Fabric.olive],
    sizes: _oneSize,
    garment: const GarmentSpec(GarmentType.watch, Fabric.black),
    description:
        'A tough digital sports watch with a stopwatch, alarm and '
        'backlight.',
    highlights: const [
      'Stopwatch and alarm',
      'Backlight',
      'Water resistant 50m',
    ],
    specs: const {
      'Case': '45mm',
      'Strap': 'Silicone',
      'Water resistance': '50m',
    },
  ),

  // ── Wallets & Accessories ─────────────────────────────────────────────────
  _product(
    id: 'p77',
    title: "Men's Black Polarised Aviator Sunglasses",
    brand: 'Basalt',
    sub: Subcategory.menAccessories,
    offers: [(Store.amazonTr, 129, 159), (Store.trendyol, 115, null)],
    rating: 4.5,
    reviews: 2011,
    art: const ProductArtSpec(
      ArtKind.sunglasses,
      Color(0xFF262626),
      accent: Color(0xFFC9A25C),
    ),
    colours: const [Fabric.black, Fabric.gold],
    sizes: _oneSize,
    garment: const GarmentSpec(GarmentType.sunglasses, Fabric.black),
    description:
        'Polarised aviators with a metal frame that cut glare from '
        'the road and the sea.',
    highlights: const [
      'Polarised lenses',
      'UV400',
      'Metal frame, case included',
    ],
    specs: const {'Lens': 'Polarised UV400', 'Frame': 'Metal'},
  ),
  _product(
    id: 'p76',
    title: "Men's Navy Cotton Baseball Cap",
    brand: 'Field Studio',
    sub: Subcategory.menAccessories,
    offers: [(Store.amazonTr, 59, null), (Store.shein, 29, null)],
    rating: 4.5,
    reviews: 1688,
    art: const ProductArtSpec(
      ArtKind.cap,
      Color(0xFF2E3B53),
      accent: Color(0xFFCDC3B2),
    ),
    colours: const [Fabric.navy, Fabric.black, Fabric.sand],
    sizes: _oneSize,
    garment: const GarmentSpec(GarmentType.cap, Fabric.navy),
    description:
        'A six-panel cotton cap with a curved brim and an adjustable '
        'strap. Keeps the sun off on hot days.',
    highlights: const ['Adjustable strap', 'Curved brim', 'Breathable eyelets'],
    specs: const {'Material': '100% cotton twill', 'Size': 'Adjustable'},
  ),
  _product(
    id: 'p78',
    title: "Men's Black Water-Resistant Laptop Backpack",
    brand: 'Halden',
    sub: Subcategory.menAccessories,
    offers: [
      (Store.amazonTr, 149, 189),
      (Store.trendyol, 139, null),
      (Store.shein, 99, null),
    ],
    rating: 4.6,
    reviews: 3360,
    art: const ProductArtSpec(
      ArtKind.handbag,
      Color(0xFF262626),
      accent: Color(0xFFC8C8C4),
    ),
    colours: const [Fabric.black, Fabric.charcoal],
    sizes: _oneSize,
    garment: const GarmentSpec(GarmentType.bag, Fabric.black),
    description:
        'A slim backpack with a padded 15.6-inch laptop sleeve, USB '
        'charging port and water-resistant fabric.',
    highlights: const [
      'Fits 15.6" laptop',
      'USB charging port',
      'Water-resistant',
    ],
    specs: const {'Material': 'Polyester', 'Size': '45 × 30 × 15cm'},
  ),
  _product(
    id: 'p174',
    title: "Men's Brown Leather Bifold Wallet",
    brand: 'Atlas & Hide',
    sub: Subcategory.menAccessories,
    offers: [(Store.amazonTr, 129, 169), (Store.trendyol, 139, null)],
    rating: 4.7,
    reviews: 5240,
    art: const ProductArtSpec(
      ArtKind.wallet,
      Color(0xFF6A4A3A),
      accent: Color(0xFFC9A25C),
    ),
    colours: const [Fabric.cocoa, Fabric.black],
    sizes: _oneSize,
    description:
        'A slim bifold in full-grain leather with eight card slots, a note '
        'pocket and RFID blocking.',
    highlights: const ['Full-grain leather', 'RFID blocking', '8 card slots'],
    specs: const {'Material': 'Full-grain cow leather', 'Size': '11 × 9 cm'},
    trending: true,
  ),
  _product(
    id: 'p175',
    title: "Men's Black Slim Leather Card Holder",
    brand: 'Atlas & Hide',
    sub: Subcategory.menAccessories,
    offers: [(Store.trendyol, 69, null), (Store.amazonTr, 75, null)],
    rating: 4.6,
    reviews: 2310,
    art: const ProductArtSpec(
      ArtKind.wallet,
      Color(0xFF262626),
      accent: Color(0xFFC8C8C4),
    ),
    colours: const [Fabric.black, Fabric.navy],
    sizes: _oneSize,
    description:
        'Four card slots and a centre pocket in a holder thin enough for a '
        'front trouser pocket.',
    highlights: const ['Ultra slim', 'Holds 6 cards', 'Smooth leather'],
    specs: const {'Material': 'Cow leather', 'Size': '10 × 7 cm'},
  ),
  _product(
    id: 'p176',
    title: "Men's Brown Leather Dress Belt",
    brand: 'Atlas & Hide',
    sub: Subcategory.menAccessories,
    offers: [(Store.shein, 79, null), (Store.amazonTr, 99, null)],
    rating: 4.5,
    reviews: 1470,
    art: const ProductArtSpec(
      ArtKind.wallet,
      Color(0xFF8A5A3B),
      accent: Color(0xFFC8C8C4),
    ),
    colours: const [Fabric.cocoa, Fabric.black],
    sizes: const ['85', '90', '95', '100', '105', '110'],
    description:
        'A 3.5cm belt in smooth leather with a brushed silver buckle, for '
        'suits and chinos alike.',
    highlights: const ['Genuine leather', 'Brushed buckle', '3.5cm wide'],
    specs: const {'Material': 'Cow leather', 'Width': '3.5 cm'},
  ),

  // ── Grooming ──────────────────────────────────────────────────────────────
  _product(
    id: 'p82',
    title: "Men's Sandalwood Beard Oil, 30ml",
    brand: 'Halden',
    sub: Subcategory.menGrooming,
    offers: [(Store.amazonTr, 69, 89), (Store.shein, 39, null)],
    rating: 4.4,
    reviews: 1132,
    art: const ProductArtSpec(
      ArtKind.serum,
      Color(0xFFC98A3D),
      accent: Color(0xFF6A4A3A),
    ),
    sizes: _oneSize,
    description:
        'A non-greasy beard oil with argan and jojoba that softens '
        'the beard and calms itchy skin.',
    highlights: const [
      'Argan and jojoba oil',
      'Sandalwood scent',
      'Dropper bottle',
    ],
    specs: const {'Size': '30ml', 'Scent': 'Sandalwood'},
  ),
  _product(
    id: 'p79',
    title: "Men's Oud Wood Eau de Parfum, 100ml",
    brand: 'Qasr',
    sub: Subcategory.menGrooming,
    offers: [(Store.amazonTr, 199, 249), (Store.trendyol, 189, null)],
    rating: 4.7,
    reviews: 3120,
    art: const ProductArtSpec(
      ArtKind.perfume,
      Color(0xFF6A4A3A),
      accent: Color(0xFFC9A25C),
    ),
    sizes: _oneSize,
    description:
        'A rich, long-lasting oud with notes of rose, saffron and '
        'amber. A classic for evenings and occasions.',
    highlights: const ['Long-lasting', 'Oud, rose and saffron', '100ml spray'],
    specs: const {
      'Size': '100ml',
      'Concentration': 'Eau de parfum',
      'Family': 'Woody oriental',
    },
    trending: true,
  ),
  _product(
    id: 'p177',
    title: "Men's Cordless Beard Trimmer with 20 Lengths",
    brand: 'Groomwell',
    sub: Subcategory.menGrooming,
    offers: [(Store.amazonTr, 149, 199), (Store.trendyol, 159, null)],
    rating: 4.6,
    reviews: 7320,
    art: const ProductArtSpec(
      ArtKind.phone,
      Color(0xFF3A3B3A),
      accent: Color(0xFFC8C8C4),
    ),
    sizes: _oneSize,
    description:
        'A precise trimmer with 20 length settings from 0.5 to 10mm, '
        'self-sharpening steel blades and 90 minutes of runtime.',
    highlights: const ['20 lengths', '90-minute battery', 'Washable head'],
    specs: const {
      'Battery': '90 minutes',
      'Charging': 'USB-C',
      'Lengths': '0.5–10 mm',
    },
    trending: true,
  ),
  _product(
    id: 'p178',
    title: "Men's Charcoal Face Wash, 150ml",
    brand: 'Groomwell',
    sub: Subcategory.menGrooming,
    offers: [(Store.shein, 39, null), (Store.amazonTr, 45, null)],
    rating: 4.4,
    reviews: 2860,
    art: const ProductArtSpec(
      ArtKind.serum,
      Color(0xFF3A3B3A),
      accent: Color(0xFFF7F5F0),
    ),
    sizes: _oneSize,
    description:
        'A deep-cleansing gel with activated charcoal that clears oil and '
        'sweat without drying the skin.',
    highlights: const ['Activated charcoal', 'For oily skin', 'Daily use'],
    specs: const {'Size': '150 ml', 'Skin type': 'Normal to oily'},
  ),
  _product(
    id: 'p179',
    title: "Men's Matte Hair Clay, 100g",
    brand: 'Groomwell',
    sub: Subcategory.menGrooming,
    offers: [(Store.trendyol, 49, null)],
    rating: 4.5,
    reviews: 1920,
    art: const ProductArtSpec(
      ArtKind.serum,
      Color(0xFFCDC3B2),
      accent: Color(0xFF262626),
    ),
    sizes: _oneSize,
    description:
        'Strong hold with a natural matte finish that lasts through the '
        'heat. Washes out with water.',
    highlights: const ['Strong hold', 'Matte finish', 'Water soluble'],
    specs: const {'Size': '100 g', 'Hold': 'Strong'},
  ),
  _product(
    id: 'p180',
    title: "Men's Soothing Aftershave Balm, 100ml",
    brand: 'Groomwell',
    sub: Subcategory.menGrooming,
    offers: [(Store.amazonTr, 69, null), (Store.trendyol, 72, null)],
    rating: 4.5,
    reviews: 1240,
    art: const ProductArtSpec(
      ArtKind.serum,
      Color(0xFF9AA58B),
      accent: Color(0xFF262626),
    ),
    sizes: _oneSize,
    description:
        'An alcohol-free balm with aloe and vitamin E that calms razor burn '
        'and leaves no greasy shine.',
    highlights: const ['Alcohol free', 'Aloe and vitamin E', 'Fast absorbing'],
    specs: const {'Size': '100 ml', 'Skin type': 'All, sensitive'},
  ),
];
