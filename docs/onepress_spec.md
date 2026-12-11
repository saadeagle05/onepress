# OnePress — Build Spec

Source of truth for design and architecture. Provided by the product owner on 2026-11-26.

## 1. Product summary
- Name: OnePress. Tagline: "Shopping in one press."
- Affiliate shopping site selling everything (fashion, shoes, tech, home, beauty, sports, kids). Users browse on OnePress and buy through affiliate links on the retailer's site (e.g. Amazon).
- Flutter Web first, then iOS and Android from the same codebase.
- Inspiration (take the best, copy none):
  - Amazon: clear search, ratings and reviews, one obvious buy button.
  - Shein: big product images, smooth infinite feed, sale badges, flash-deal timers.
  - Trendyol: curated collections, personalised "For you" feed.
  - Alibaba: strong filters, side-by-side comparison.
- Signature feature: **Outfit Builder** — a 2D model the user dresses by tapping items, then buys the whole look in one press.
- Goal: premium and hand-crafted, never template- or AI-looking.
- Build step by step; ask before big architectural decisions.

## 2. Tech stack
- Flutter (latest stable), Material 3 with a fully custom theme.
- Riverpod. go_router with clean URLs: `/`, `/search`, `/product/:id`, `/outfit`, `/compare`, `/saved`, `/account`, `/login`.
- Firebase: Auth (email/password, Google, Apple), Firestore, Storage, Cloud Functions (product sync, affiliate click tracking, price-drop alerts), Hosting, Analytics.
- Fonts via google_fonts: Fraunces (headings), Inter (body).
- Responsive 360 px → 1440 px; max content width 1280 px.

## 3. Design system
### Colours (light)
| Token | Hex | Use |
|---|---|---|
| primary (coral) | #D63A24 | Logo, primary buttons, selected chips/sizes, active states |
| primaryHover | #B02E1B | Hover/pressed primary |
| charcoal | #1E1E1E | Main text, hero, footer, sale badges, countdown |
| background | #FAF8F6 | Page background |
| surface | #FFFFFF | Cards, header, panels |
| tint | #FFE9E4 | Soft sections, product image tiles, highlights |
| border | #EAE4DE | Dividers, card borders |
| inputBorder | #DDD5CE | Text field borders |
| muted | #6B665C | Secondary text, labels |
| onDarkMuted | #D9D6D0 | Secondary text on charcoal |
| star | #B9800F | Rating stars |

Dark mode: background #161816, surface #222523, text #F2EEE4, muted #A8A59C, border #333733, primary #FF8A75.

WCAG AA (4.5:1 body text). White on coral only at #D63A24 or darker.

### Typography
- Display/H1: Fraunces 400, 56–60 px desktop, 36 px mobile, letter-spacing −0.02em.
- H2: Fraunces 400, 34–36 px desktop, 24 px mobile.
- Body: Inter 400, 15–16 px, line height 1.5.
- Labels/buttons: Inter 500–600, 14–16 px. Small caps-style labels: 12–13 px, uppercase, letter-spacing 0.06–0.1em.

### Shape, spacing, motion
- Radius: cards 16, panels/hero 24–28, buttons/chips pill.
- Shadows: `0 1px 2px rgba(30,30,30,.06)` + `0 8px 24px rgba(30,30,30,.06)`.
- Spacing: 4, 8, 12, 16, 20, 24, 32, 48, 56, 72.
- Touch targets ≥ 44×44.
- Motion: cards lift 4 px on hover (250 ms ease); pages fade + slide; clothing snaps onto model with gentle scale bounce (300–350 ms); colour changes animate; respect reduce motion.

### Anti-AI-look rules
- No purple-blue gradients, no glassmorphism, no emoji as icons, no mixed stock icon packs.
- One line-icon style (1.8 px stroke, rounded joins).
- Real typographic hierarchy and generous white space over decoration.

## 4. Reusable components (`lib/ui/components/`)
- **OnePressLogo** — lowercase "onepress", Fraunces 600, coral, small coral dot to the right.
- **ProductCard** — white card, 4:5 image on tint, 44 px heart top-right, optional sale badge top-left (charcoal pill, white text), brand (small uppercase muted), name (2 lines max), stars + review count, price, optional struck old price. Lifts on hover.
- **PrimaryButton / OutlineButton** — pill, 48–56 px tall.
- **CategoryChip** — pill; selected = coral fill, off-white text; "Deals" chip uses tint.
- **SearchBar** — pill, 48 px, search icon left, camera (visual search) right, coral focus ring.
- **SectionHeader** — Fraunces title + muted subtitle + optional "See all".
- **CountdownTimer** — three charcoal boxes hh : mm : ss ticking every second.
- Toggle switch, segmented Tabs, Filter checkbox, Price range slider.

## 5. Screens
### Splash (mobile)
Off-white bg, "onepress" fades in, coral dot presses down with a ripple, tagline fades in. Under 2 s.

### Home
- Header: logo, wide search, Saved (heart), Outfit Builder (hanger), "Sign in" outline button. Category chips row: All, Fashion, Shoes, Tech, Home, Beauty, Sports, Kids, Deals.
- Hero: charcoal rounded banner. Left: label "New · Outfit Builder", headline "Build your whole look in one press.", short text, buttons "Try the Outfit Builder" and "Shop new arrivals". Right: light panel with dressed 2D model, floating price tags, "Buy the look · $total" pill.
- Trending this week (grid). Flash deals (tint section, live countdown, discounted grid). Editorial collections: "The weekend uniform", "Under $20", "Soft light, slow evenings". For you (infinite grid).
- Footer: charcoal, logo, columns (Company, Help, Follow), disclosure: "OnePress may earn a commission from purchases made through links on this site."

### Login / Sign up
Desktop split: left charcoal panel (logo, "Your whole look, one press away.", three benefit ticks, 2D model); right off-white panel: "Welcome back", email + password (labels above), "Forgot password?", coral "Log in", "or" divider, "Continue with Google", "Continue with Apple", "New to OnePress? Create an account". Mobile: panel becomes a short top banner.

### Search results
Title 'Results for "query"', count, Sort (Relevance, Price, Top rated, Newest). Left filter panel (price slider, rating, brand, colour swatches, "Clear all"); bottom sheet on mobile. Cards have a "Compare" checkbox; with 2–3 ticked, floating charcoal bar "N items ready to compare" + "Compare now".

### Product page
Breadcrumb. Left: large gallery + 4 thumbnails. Right: brand, title (Fraunces), stars + reviews, price, highlights, colour swatches, size chips, coral "Buy now on [retailer]" (new tab + logs click), outline "Add to outfit", affiliate disclosure. Below: tabs (Details, Reviews, Specs) and "Complete the look" row.

### Outfit Builder
- Left: categories (Tops, Bottoms, Shoes; Outerwear and Accessories later).
- Centre: white stage with 2D model, skin-tone selector, hint "Tap an item to dress the model".
- Right (desktop) / bottom drawer (mobile): item grid; selected = coral border + check.
- Tap layers item onto model with snap animation.
- Header actions: Shuffle, Save outfit, Share look (export image).
- Sticky bottom bar: chip per piece with price, total, coral "Buy the whole look" (opens each affiliate link).
- Technical: transparent PNG/WebP per item, aligned to same pose and canvas. Stack order: body, bottoms, tops, outerwear, shoes, accessories. Store layer, category, imageUrl in Firestore.

### Compare
Up to 3 products side by side: image, name, price, rating, key specs, sizes, delivery. Best value per row highlighted with a tint pill. "Buy" under each. Horizontal scroll on small screens.

### Saved
Segmented tabs "Items" / "Outfits". Items: ProductCards with "Price dropped" badge. Outfits: dressed model, pieces, total, "Open look".

### Account
Header card: avatar, name, "Style profile" chips (favourite categories, sizes). Settings: Personal details, Preferences, Language, Help, price-drop alerts toggle, dark mode toggle, Log out.

### Mobile layout
Bottom nav: Home, Search, raised coral circular Outfit Builder button (centre), Saved, Account. Swipe product images; swipe items in Outfit Builder.

## 6. Firestore data model
```
products/{productId}
  title, brand, category, subcategory, description, highlights[],
  price, oldPrice?, currency, rating, reviewCount,
  images[], tintColor, colors[], sizes[],
  affiliateUrl, retailer, isDeal, dealEndsAt?,
  outfit?: { layer: "top"|"bottom"|"shoes"|"outerwear"|"accessory", modelImageUrl }
  createdAt, updatedAt

users/{uid}
  displayName, email, photoUrl, favouriteCategories[], sizes{}, darkMode, priceAlerts

users/{uid}/saved/{productId}        savedAt, priceWhenSaved
users/{uid}/outfits/{outfitId}       name, items{top, bottom, shoes, ...}, total, createdAt

collections/{collectionId}           title, subtitle, productIds[], order
clicks/{clickId}                     productId, uid?, source ("product"|"outfit"|"compare"), createdAt
```
Rules: products and collections public read, admin-only write; users read/write only their own docs; clicks create-only.
Functions: (1) scheduled product/price sync from affiliate feed, (2) trackClick before redirect, (3) price-drop notifications for saved items.

## 7. Folder structure
```
lib/
  main.dart
  app/            router.dart, theme.dart, tokens.dart
  ui/components/  reusable widgets
  features/
    home/ search/ product/ outfit_builder/ compare/ saved/ account/ auth/
      data/ (repositories)   domain/ (models)   presentation/ (screens, widgets, providers)
  services/       firebase, analytics, affiliate_link
```

## 8. Build order
1. Theme and design tokens (tokens.dart, theme.dart) incl. dark mode.
2. Reusable components + component gallery page.
3. Firebase setup, models, repositories (mock JSON first, then Firestore).
4. Home page.
5. Product page and ProductCard linking.
6. Search with filters and compare selection.
7. Outfit Builder.
8. Compare, Saved, Account, Login.
9. Cloud Functions and security rules.
10. Responsive polish, animations, accessibility pass, then mobile apps.

## 9. Quality rules
- Null-safe, strongly typed Dart; no `dynamic` unless unavoidable.
- Every interactive element keyboard reachable on web with a semantic label.
- Cached, lazy-loaded images; builder lists for infinite scroll.
- Small composable widgets; no screen file over ~300 lines.
- Affiliate disclosure near buy buttons and in the footer.
- After each step: what was built, how to run it, what comes next.
