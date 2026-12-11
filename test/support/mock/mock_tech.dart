part of 'mock_catalog.dart';

/// The Tech section: 6 best-selling products per subcategory.
final List<Product> _tech = [
  // ── Earbuds & Headphones ──────────────────────────────────────────────────
  _product(
    id: 'p18',
    title: 'Wireless Noise-Cancelling Over-Ear Headphones',
    brand: 'Verde',
    sub: Subcategory.techAudio,
    offers: [(Store.amazonTr, 899, 1099), (Store.trendyol, 949, null)],
    rating: 4.7,
    reviews: 4120,
    art: const ProductArtSpec(
      ArtKind.headphones,
      Color(0xFF3A3B3A),
      accent: Color(0xFF262626),
    ),
    colours: const [Fabric.charcoal, Fabric.sand],
    sizes: _oneSize,
    description:
        'Adaptive noise cancelling, 40-hour battery and plush memory-foam '
        'cushions for long flights.',
    highlights: const [
      '40-hour battery',
      'Adaptive ANC',
      'Multipoint Bluetooth',
    ],
    specs: const {'Battery': '40 hours', 'Charging': 'USB-C', 'Weight': '254g'},
    trending: true,
    dealIn: const Duration(hours: 5, minutes: 20),
  ),
  _product(
    id: 'p19',
    title: 'Wireless Foldable On-Ear Headphones',
    brand: 'Verde',
    sub: Subcategory.techAudio,
    offers: [(Store.amazonTr, 549, null)],
    rating: 4.4,
    reviews: 1310,
    art: const ProductArtSpec(
      ArtKind.headphones,
      Color(0xFFD8C2A3),
      accent: Color(0xFF6A4A3A),
    ),
    colours: const [Fabric.sand, Fabric.charcoal],
    sizes: _oneSize,
    description: 'Light everyday headphones with a warm, balanced sound.',
    highlights: const ['30-hour battery', 'Foldable', 'Built-in mic'],
    specs: const {'Battery': '30 hours', 'Charging': 'USB-C', 'Weight': '210g'},
  ),
  _product(
    id: 'p88',
    title: 'Wireless Bluetooth Earbuds with Charging Case',
    brand: 'Halden',
    sub: Subcategory.techAudio,
    offers: [
      (Store.amazonTr, 149, 199),
      (Store.trendyol, 139, null),
      (Store.shein, 89, null),
    ],
    rating: 4.4,
    reviews: 6210,
    art: const ProductArtSpec(
      ArtKind.headphones,
      Color(0xFFF7F5F0),
      accent: Color(0xFF3A3B3A),
    ),
    sizes: _oneSize,
    description:
        'True wireless earbuds with noise reduction for calls and up '
        'to 30 hours with the case.',
    highlights: const [
      'Up to 30 hours with case',
      'Call noise reduction',
      'Water resistant IPX5',
    ],
    specs: const {
      'Battery': '6h + 24h case',
      'Bluetooth': '5.3',
      'Water resistance': 'IPX5',
    },
    trending: true,
  ),
  _product(
    id: 'p181',
    title: 'Wireless Sports Earbuds with Ear Hooks',
    brand: 'Soundpeak',
    sub: Subcategory.techAudio,
    offers: [(Store.shein, 79, 99), (Store.amazonTr, 99, null)],
    rating: 4.4,
    reviews: 3650,
    art: const ProductArtSpec(
      ArtKind.headphones,
      Color(0xFF262626),
      accent: Color(0xFF9AA58B),
    ),
    colours: const [Fabric.black, Fabric.white],
    sizes: _oneSize,
    description:
        'Secure ear hooks keep these in through sprints and burpees. '
        'Sweat-proof, with 9 hours per charge.',
    highlights: const ['IPX7 sweat proof', 'Secure ear hooks', '36h with case'],
    specs: const {
      'Battery': '9 h (36 h with case)',
      'Water resistance': 'IPX7',
      'Bluetooth': '5.3',
    },
  ),
  _product(
    id: 'p182',
    title: 'Active Noise-Cancelling Wireless Earbuds',
    brand: 'Verde',
    sub: Subcategory.techAudio,
    offers: [(Store.amazonTr, 299, 379), (Store.trendyol, 319, null)],
    rating: 4.6,
    reviews: 8740,
    art: const ProductArtSpec(
      ArtKind.headphones,
      Color(0xFFF7F5F0),
      accent: Color(0xFFC8C8C4),
    ),
    colours: const [Fabric.white, Fabric.black],
    sizes: _oneSize,
    description:
        'Hybrid noise cancelling, a clear transparency mode and six mics for '
        'calls, in a pocket-sized wireless case.',
    highlights: const ['Hybrid ANC', 'Wireless charging case', '6-mic calls'],
    specs: const {
      'Battery': '8 h (30 h with case)',
      'Charging': 'USB-C, Qi wireless',
      'Bluetooth': '5.3',
    },
    trending: true,
  ),
  _product(
    id: 'p183',
    title: 'Open-Ear Bone Conduction Headphones',
    brand: 'Soundpeak',
    sub: Subcategory.techAudio,
    offers: [(Store.amazonTr, 249, null)],
    rating: 4.5,
    reviews: 1290,
    art: const ProductArtSpec(
      ArtKind.headphones,
      Color(0xFF3A3B3A),
      accent: Color(0xFFC07052),
    ),
    colours: const [Fabric.charcoal, Fabric.blush],
    sizes: _oneSize,
    description:
        'Sound through your cheekbones, so your ears stay open to traffic on '
        'outdoor runs and rides.',
    highlights: const ['Open-ear design', '8-hour battery', 'IP67'],
    specs: const {
      'Battery': '8 hours',
      'Water resistance': 'IP67',
      'Weight': '29g',
    },
  ),

  // ── Smartwatches ──────────────────────────────────────────────────────────
  _product(
    id: 'p36',
    title: 'Fitness Smartwatch with Heart-Rate and Sleep Tracking',
    brand: 'Novo',
    sub: Subcategory.techSmartwatches,
    offers: [
      (Store.amazonTr, 699, 849),
      (Store.trendyol, 729, null),
      (Store.shein, 719, null),
    ],
    rating: 4.3,
    reviews: 3021,
    art: const ProductArtSpec(
      ArtKind.watch,
      Color(0xFF3A3B3A),
      accent: Color(0xFF262626),
    ),
    colours: const [Fabric.charcoal, Fabric.white],
    sizes: _oneSize,
    description:
        'Heart rate, sleep, GPS and 7-day battery in a light aluminium '
        'case. Works with iPhone and Android.',
    highlights: const ['Built-in GPS', '7-day battery', 'AMOLED screen'],
    specs: const {
      'Case': '44mm aluminium',
      'Battery': 'Up to 7 days',
      'Water resistance': '5 ATM',
    },
    trending: true,
    dealIn: const Duration(hours: 9, minutes: 45),
  ),
  _product(
    id: 'p184',
    title: 'AMOLED Smartwatch with GPS, 46mm',
    brand: 'Pulse',
    sub: Subcategory.techSmartwatches,
    offers: [(Store.amazonTr, 699, 849), (Store.trendyol, 729, null)],
    rating: 4.7,
    reviews: 5410,
    art: const ProductArtSpec(
      ArtKind.watch,
      Color(0xFF3A3B3A),
      accent: Color(0xFF262626),
    ),
    colours: const [Fabric.charcoal, Fabric.silver],
    sizes: _oneSize,
    description:
        'A bright always-on AMOLED screen, built-in GPS, heart-rate and SpO2 '
        'tracking, and calls from your wrist.',
    highlights: const ['Built-in GPS', 'Always-on AMOLED', '7-day battery'],
    specs: const {
      'Display': '1.43" AMOLED',
      'Battery': 'Up to 7 days',
      'Water resistance': '5 ATM',
    },
    trending: true,
  ),
  _product(
    id: 'p185',
    title: 'Slim Fitness Tracker Band with Heart-Rate',
    brand: 'Pulse',
    sub: Subcategory.techSmartwatches,
    offers: [(Store.shein, 119, null), (Store.amazonTr, 139, null)],
    rating: 4.4,
    reviews: 6890,
    art: const ProductArtSpec(
      ArtKind.watch,
      Color(0xFF262626),
      accent: Color(0xFF262626),
    ),
    colours: const [Fabric.black, Fabric.blush, Fabric.sage],
    sizes: _oneSize,
    description:
        'A light band that counts steps, tracks sleep and heart rate, and '
        'runs for two weeks on a charge.',
    highlights: const ['14-day battery', 'Sleep tracking', '100+ sport modes'],
    specs: const {
      'Display': '1.1" AMOLED',
      'Battery': 'Up to 14 days',
      'Water resistance': '5 ATM',
    },
  ),
  _product(
    id: 'p186',
    title: "Kids' GPS Smartwatch with Video Calling",
    brand: 'Pulse',
    sub: Subcategory.techSmartwatches,
    offers: [(Store.amazonTr, 249, null), (Store.trendyol, 265, null)],
    rating: 4.3,
    reviews: 1170,
    art: const ProductArtSpec(
      ArtKind.watch,
      Color(0xFF8FA6C1),
      accent: Color(0xFFF7F5F0),
    ),
    colours: const [Fabric.denim, Fabric.blush],
    sizes: _oneSize,
    description:
        'A 4G watch with GPS location, video calls to approved contacts and '
        'an SOS button, so parents can relax.',
    highlights: const ['4G video calls', 'GPS location', 'SOS button'],
    specs: const {
      'Connectivity': '4G nano-SIM',
      'Battery': '2 days',
      'Water resistance': 'IP67',
    },
  ),
  _product(
    id: 'p187',
    title: 'Rugged Outdoor Smartwatch, 100m Water-Resistant',
    brand: 'Terra Tech',
    sub: Subcategory.techSmartwatches,
    offers: [(Store.trendyol, 549, null), (Store.amazonTr, 579, null)],
    rating: 4.6,
    reviews: 2080,
    art: const ProductArtSpec(
      ArtKind.watch,
      Color(0xFF6D6E48),
      accent: Color(0xFF262626),
    ),
    colours: const [Fabric.olive, Fabric.black],
    sizes: _oneSize,
    description:
        'Military-grade toughness, dual-band GPS, a compass and a 21-day '
        'battery for desert camping and hiking.',
    highlights: const ['Dual-band GPS', '21-day battery', '10 ATM'],
    specs: const {
      'Display': '1.39" transflective',
      'Battery': 'Up to 21 days',
      'Water resistance': '10 ATM',
    },
  ),
  _product(
    id: 'p188',
    title: 'Rose Gold Smartwatch with Mesh Strap',
    brand: 'Lumo',
    sub: Subcategory.techSmartwatches,
    offers: [(Store.shein, 189, 229), (Store.trendyol, 199, null)],
    rating: 4.3,
    reviews: 2540,
    art: const ProductArtSpec(
      ArtKind.watch,
      Color(0xFFD8A58F),
      accent: Color(0xFFD8A58F),
    ),
    colours: const [Fabric.blush, Fabric.silver],
    sizes: _oneSize,
    description:
        'An elegant smartwatch with a slim case and mesh strap that looks '
        'like jewellery and tracks like a sports watch.',
    highlights: const ['Mesh strap', 'Bluetooth calls', 'Cycle tracking'],
    specs: const {
      'Display': '1.32" IPS',
      'Battery': 'Up to 5 days',
      'Water resistance': 'IP68',
    },
  ),

  // ── Phone Accessories ─────────────────────────────────────────────────────
  _product(
    id: 'p189',
    title: 'Clear MagSafe Phone Case',
    brand: 'Shieldline',
    sub: Subcategory.techPhoneAccessories,
    offers: [(Store.shein, 29, null), (Store.amazonTr, 49, null)],
    rating: 4.5,
    reviews: 9820,
    art: const ProductArtSpec(
      ArtKind.phone,
      Color(0xFFE9ECEF),
      accent: Color(0xFFC8C8C4),
    ),
    colours: const [Fabric.white],
    sizes: const ['iPhone 15', 'iPhone 15 Pro', 'iPhone 16', 'iPhone 16 Pro'],
    description:
        'A crystal-clear case with built-in magnets for MagSafe chargers and '
        'mounts. Anti-yellowing and drop tested.',
    highlights: const [
      'MagSafe compatible',
      'Anti-yellowing',
      '2m drop tested',
    ],
    specs: const {'Material': 'Polycarbonate and TPU', 'Drop test': '2 m'},
    trending: true,
  ),
  _product(
    id: 'p190',
    title: 'Tempered Glass Screen Protector, 3-Pack',
    brand: 'Shieldline',
    sub: Subcategory.techPhoneAccessories,
    offers: [(Store.amazonTr, 39, 59), (Store.trendyol, 45, null)],
    rating: 4.6,
    reviews: 12400,
    art: const ProductArtSpec(
      ArtKind.phone,
      Color(0xFFC8C8C4),
      accent: Color(0xFF262626),
    ),
    sizes: const ['iPhone 15', 'iPhone 16', 'Galaxy S24', 'Galaxy S25'],
    description:
        'Three 9H tempered glass protectors with an alignment frame, so they '
        'go on straight and bubble-free.',
    highlights: const ['9H hardness', 'Alignment frame', 'Case friendly'],
    specs: const {'Pack': '3', 'Thickness': '0.33 mm'},
  ),
  _product(
    id: 'p191',
    title: 'Magnetic Car Phone Mount for Air Vents',
    brand: 'Roadwise',
    sub: Subcategory.techPhoneAccessories,
    offers: [(Store.trendyol, 59, null), (Store.amazonTr, 69, null)],
    rating: 4.4,
    reviews: 4310,
    art: const ProductArtSpec(
      ArtKind.phone,
      Color(0xFF262626),
      accent: Color(0xFF6F7278),
    ),
    sizes: _oneSize,
    description:
        'Strong magnets hold your phone steady on bumpy roads, and the clip '
        'grips any air vent.',
    highlights: const ['N52 magnets', '360° rotation', 'One-hand use'],
    specs: const {'Fits': 'Phones 4.7–7"', 'Mount': 'Air vent clip'},
  ),
  _product(
    id: 'p192',
    title: 'Bluetooth Selfie Stick Tripod with Remote',
    brand: 'Lumo',
    sub: Subcategory.techPhoneAccessories,
    offers: [(Store.shein, 45, null), (Store.amazonTr, 59, null)],
    rating: 4.5,
    reviews: 5560,
    art: const ProductArtSpec(
      ArtKind.phone,
      Color(0xFF3A3B3A),
      accent: Color(0xFFC8C8C4),
    ),
    sizes: _oneSize,
    description:
        'A selfie stick that opens into a steady tripod, with a detachable '
        'Bluetooth remote for group photos.',
    highlights: const ['Tripod and stick', 'Bluetooth remote', 'Extends to 1m'],
    specs: const {'Length': '20–100 cm', 'Weight': '180 g'},
  ),
  _product(
    id: 'p193',
    title: 'Leather Phone Wallet Case with Card Slots',
    brand: 'Shieldline',
    sub: Subcategory.techPhoneAccessories,
    offers: [(Store.trendyol, 79, 99), (Store.amazonTr, 89, null)],
    rating: 4.4,
    reviews: 1830,
    art: const ProductArtSpec(
      ArtKind.wallet,
      Color(0xFF8A5A3B),
      accent: Color(0xFFC9A25C),
    ),
    colours: const [Fabric.cocoa, Fabric.black],
    sizes: const ['iPhone 15', 'iPhone 16', 'Galaxy S24'],
    description:
        'A folio case in soft leather with three card slots and a stand, so '
        'you can leave the wallet at home.',
    highlights: const ['3 card slots', 'Folds into a stand', 'Magnetic clasp'],
    specs: const {'Material': 'PU leather', 'Card slots': '3'},
  ),
  _product(
    id: 'p194',
    title: 'Adjustable Aluminium Phone Stand',
    brand: 'Deskmate',
    sub: Subcategory.techPhoneAccessories,
    offers: [(Store.amazonTr, 49, null), (Store.shein, 52, null)],
    rating: 4.6,
    reviews: 3240,
    art: const ProductArtSpec(
      ArtKind.phone,
      Color(0xFFC8C8C4),
      accent: Color(0xFF6F7278),
    ),
    sizes: _oneSize,
    description:
        'A solid aluminium stand that tilts and rises to eye level for '
        'video calls, recipes and watching on your desk.',
    highlights: const ['Height adjustable', 'Non-slip pads', 'Folds flat'],
    specs: const {'Material': 'Aluminium alloy', 'Fits': 'Phones and tablets'},
  ),

  // ── Chargers & Power Banks ────────────────────────────────────────────────
  _product(
    id: 'p90',
    title: '20,000mAh Fast-Charging Power Bank, USB-C',
    brand: 'Basalt',
    sub: Subcategory.techChargers,
    offers: [(Store.amazonTr, 99, 129), (Store.shein, 69, null)],
    rating: 4.5,
    reviews: 3388,
    art: const ProductArtSpec(
      ArtKind.phone,
      Color(0xFF3A3B3A),
      accent: Color(0xFFC8C8C4),
    ),
    sizes: _oneSize,
    description:
        'A compact power bank that charges a phone up to four times, '
        'with 22.5W fast charging.',
    highlights: const ['20,000mAh', '22.5W fast charging', 'USB-C in and out'],
    specs: const {'Capacity': '20,000mAh', 'Output': '22.5W'},
  ),
  _product(
    id: 'p195',
    title: '65W USB-C GaN Fast Charger, 3 Ports',
    brand: 'Voltix',
    sub: Subcategory.techChargers,
    offers: [(Store.amazonTr, 129, 169), (Store.trendyol, 139, null)],
    rating: 4.7,
    reviews: 7650,
    art: const ProductArtSpec(
      ArtKind.phone,
      Color(0xFFF7F5F0),
      accent: Color(0xFF6F7278),
    ),
    sizes: _oneSize,
    description:
        'One small charger for your laptop, phone and earbuds at once, with '
        'an EU plug that fits sockets in Turkey.',
    highlights: const ['65W total', '2 USB-C + 1 USB-A', 'EU plug'],
    specs: const {'Output': '65 W max', 'Ports': '2 × USB-C, 1 × USB-A'},
    trending: true,
  ),
  _product(
    id: 'p196',
    title: 'Magnetic Wireless Power Bank, 10,000mAh',
    brand: 'Voltix',
    sub: Subcategory.techChargers,
    offers: [(Store.shein, 99, null), (Store.amazonTr, 119, null)],
    rating: 4.5,
    reviews: 4180,
    art: const ProductArtSpec(
      ArtKind.phone,
      Color(0xFFD8C2A3),
      accent: Color(0xFFF7F5F0),
    ),
    colours: const [Fabric.sand, Fabric.black, Fabric.white],
    sizes: _oneSize,
    description:
        'Snaps onto the back of your phone and charges it wirelessly, with '
        'a fold-out kickstand for videos.',
    highlights: const ['Magnetic wireless', 'Kickstand', 'USB-C 20W'],
    specs: const {
      'Capacity': '10,000 mAh',
      'Output': '15 W wireless, 20 W USB-C',
    },
  ),
  _product(
    id: 'p197',
    title: '3-in-1 Wireless Charging Stand',
    brand: 'Voltix',
    sub: Subcategory.techChargers,
    offers: [(Store.amazonTr, 179, null), (Store.trendyol, 189, null)],
    rating: 4.5,
    reviews: 2310,
    art: const ProductArtSpec(
      ArtKind.phone,
      Color(0xFF262626),
      accent: Color(0xFFC8C8C4),
    ),
    sizes: _oneSize,
    description:
        'Charges your phone, watch and earbuds overnight from one plug. '
        'A tidy bedside upgrade.',
    highlights: const [
      'Phone, watch, earbuds',
      '15W fast wireless',
      'Night mode',
    ],
    specs: const {'Output': '15 W', 'Includes': 'Adapter and cable'},
  ),
  _product(
    id: 'p198',
    title: 'Braided USB-C to USB-C Cable, 2m, 2-Pack',
    brand: 'Voltix',
    sub: Subcategory.techChargers,
    offers: [(Store.shein, 25, null), (Store.trendyol, 29, null)],
    rating: 4.6,
    reviews: 11200,
    art: const ProductArtSpec(
      ArtKind.phone,
      Color(0xFF3A3B3A),
      accent: Color(0xFFC07052),
    ),
    sizes: _oneSize,
    description:
        'Tough nylon-braided cables that fast-charge at up to 100W and reach '
        'from the socket to the sofa.',
    highlights: const ['100W fast charging', 'Nylon braided', '2m long'],
    specs: const {'Length': '2 m', 'Pack': '2'},
  ),
  _product(
    id: 'p199',
    title: 'Dual USB-C Car Charger, 45W',
    brand: 'Roadwise',
    sub: Subcategory.techChargers,
    offers: [(Store.trendyol, 59, 79), (Store.amazonTr, 69, null)],
    rating: 4.5,
    reviews: 2760,
    art: const ProductArtSpec(
      ArtKind.phone,
      Color(0xFF262626),
      accent: Color(0xFFC8C8C4),
    ),
    sizes: _oneSize,
    description:
        'Fast-charges two phones at once on the road, in a flush metal body '
        'that sits neatly in the socket.',
    highlights: const ['45W total', 'Two USB-C ports', 'Metal body'],
    specs: const {'Output': '45 W max', 'Input': '12–24 V'},
  ),

  // ── Speakers ──────────────────────────────────────────────────────────────
  _product(
    id: 'p200',
    title: 'Portable Waterproof Bluetooth Speaker',
    brand: 'Soundpeak',
    sub: Subcategory.techSpeakers,
    offers: [(Store.amazonTr, 199, 249), (Store.trendyol, 219, null)],
    rating: 4.7,
    reviews: 9130,
    art: const ProductArtSpec(
      ArtKind.speaker,
      Color(0xFF3A3B3A),
      accent: Color(0xFFC07052),
    ),
    colours: const [Fabric.charcoal, Fabric.terracotta, Fabric.sage],
    sizes: _oneSize,
    description:
        'Big, clear sound in a speaker you can drop in the pool. Floats, '
        'survives sand and plays for 16 hours.',
    highlights: const ['IP67 waterproof', '16-hour battery', 'It floats'],
    specs: const {
      'Battery': '16 hours',
      'Water resistance': 'IP67',
      'Output': '20 W',
    },
    trending: true,
  ),
  _product(
    id: 'p201',
    title: 'Smart Speaker with Voice Assistant',
    brand: 'Echoform',
    sub: Subcategory.techSpeakers,
    offers: [(Store.amazonTr, 249, null)],
    rating: 4.6,
    reviews: 6420,
    art: const ProductArtSpec(
      ArtKind.speaker,
      Color(0xFFD8C2A3),
      accent: Color(0xFF6F7278),
    ),
    colours: const [Fabric.sand, Fabric.charcoal],
    sizes: _oneSize,
    description:
        'Plays music, sets timers and controls your smart lights by voice, '
        'in English and Turkish.',
    highlights: const [
      'English and Turkish',
      'Smart-home hub',
      'Room-filling sound',
    ],
    specs: const {'Connectivity': 'Wi-Fi, Bluetooth', 'Power': 'Mains'},
  ),
  _product(
    id: 'p202',
    title: 'Mini Clip-On Bluetooth Speaker',
    brand: 'Soundpeak',
    sub: Subcategory.techSpeakers,
    offers: [(Store.shein, 59, null), (Store.amazonTr, 69, null)],
    rating: 4.4,
    reviews: 3870,
    art: const ProductArtSpec(
      ArtKind.speaker,
      Color(0xFFC07052),
      accent: Color(0xFF262626),
    ),
    colours: const [Fabric.terracotta, Fabric.black, Fabric.sage],
    sizes: _oneSize,
    description:
        'A palm-sized speaker with a strap that clips to a bag or bike, for '
        'music on the move.',
    highlights: const ['Clip-on strap', '10-hour battery', 'Splash proof'],
    specs: const {'Battery': '10 hours', 'Water resistance': 'IP67'},
  ),
  _product(
    id: 'p203',
    title: 'Party Speaker with RGB Lights, 80W',
    brand: 'Boombay',
    sub: Subcategory.techSpeakers,
    offers: [(Store.trendyol, 449, 549), (Store.amazonTr, 479, null)],
    rating: 4.5,
    reviews: 1740,
    art: const ProductArtSpec(
      ArtKind.speaker,
      Color(0xFF262626),
      accent: Color(0xFFB9A7C9),
    ),
    sizes: _oneSize,
    description:
        'Deep bass and a light show for garden gatherings, with a handle, '
        'wheels and a karaoke mic input.',
    highlights: const ['80W output', 'Light show', 'Mic input'],
    specs: const {'Output': '80 W', 'Battery': '12 hours'},
  ),
  _product(
    id: 'p204',
    title: 'Wooden Bookshelf Speakers, Pair',
    brand: 'Echoform',
    sub: Subcategory.techSpeakers,
    offers: [(Store.amazonTr, 599, null)],
    rating: 4.7,
    reviews: 820,
    art: const ProductArtSpec(
      ArtKind.speaker,
      Color(0xFF8A5A3B),
      accent: Color(0xFF262626),
    ),
    sizes: _oneSize,
    description:
        'A pair of walnut-finish active speakers with Bluetooth, optical and '
        'turntable inputs.',
    highlights: const ['Walnut finish', 'Bluetooth and optical', 'Phono input'],
    specs: const {'Output': '2 × 30 W', 'Inputs': 'Bluetooth, optical, RCA'},
  ),
  _product(
    id: 'p205',
    title: 'Soundbar with Wireless Subwoofer',
    brand: 'Echoform',
    sub: Subcategory.techSpeakers,
    offers: [(Store.amazonTr, 799, 999), (Store.trendyol, 849, null)],
    rating: 4.6,
    reviews: 2950,
    art: const ProductArtSpec(
      ArtKind.speaker,
      Color(0xFF3A3B3A),
      accent: Color(0xFF262626),
    ),
    sizes: _oneSize,
    description:
        'Cinema sound for your TV: a slim soundbar, a wireless subwoofer and '
        'a dialogue mode for clear voices.',
    highlights: const ['Wireless subwoofer', 'Dialogue mode', 'HDMI eARC'],
    specs: const {'Output': '300 W', 'Connectivity': 'HDMI eARC, Bluetooth'},
  ),
];
