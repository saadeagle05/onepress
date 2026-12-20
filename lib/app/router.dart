import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../admin/admin_root.dart' deferred as admin;
import '../features/account/account_screen.dart';
import '../features/compare/compare_screen.dart' deferred as compare;
import '../features/gallery/gallery_screen.dart' deferred as gallery;
import '../features/home/home_screen.dart';
import '../features/campaign/campaign_screen.dart' deferred as campaign;
import '../features/info/info_page.dart' deferred as info;
import '../features/login/login_screen.dart' deferred as login;
import '../features/not_found/not_found_screen.dart';
import '../features/outfit/outfit_builder_screen.dart' deferred as outfit;
import '../features/product/product_screen.dart';
import '../features/saved/saved_screen.dart';
import '../features/search/search_screen.dart';
import '../data/models/product.dart';
import '../data/search.dart';
import '../l10n/l10n.dart';
import '../ui/components/app_shell.dart';
import 'deferred_page.dart';
import 'motion.dart';

/// Route paths and helpers for building locations with parameters.
abstract final class Routes {
  /// Old address of the removed splash screen. It now goes straight Home.
  static const splash = '/splash';
  static const home = '/';
  static const login = '/login';

  /// The team's sign-in page. Once signed in it moves on to the dashboard.
  static const adminLogin = '/admin/login';
  static const outfit = '/outfit';
  static const productPattern = '/product/:id';
  static const account = '/account';
  static const search = '/search';
  static const saved = '/saved';
  static const compare = '/compare';
  static const gallery = '/gallery';

  // Trust pages, linked from the footer and the Account screen.
  static const about = '/about';
  static const contact = '/contact';
  static const privacy = '/privacy';
  static const terms = '/terms';
  static const affiliateDisclosure = '/affiliate-disclosure';
  static const faq = '/faq';

  /// A campaign landing page from Admin → Campaigns.
  static String campaign(String slug) => '/c/${Uri.encodeComponent(slug)}';

  static String product(String id) => '/product/${Uri.encodeComponent(id)}';

  /// Search link. [category] limits results to one section ("Men"), and
  /// [subcategory] to one part of it ("Jeans").
  static String searchFor(
    String query, {
    ProductCategory? category,
    Subcategory? subcategory,
  }) {
    final section = category ?? subcategory?.section;
    final params = {
      if (query.trim().isNotEmpty) 'q': query.trim(),
      if (section != null) 'category': section.name,
      if (subcategory != null && subcategory.section == section)
        'sub': subcategory.slug,
    };
    return Uri(
      path: search,
      queryParameters: params.isEmpty ? null : params,
    ).toString();
  }

  /// A section page ("Women"), optionally opened on one subcategory.
  static String searchCategory(
    ProductCategory category, {
    Subcategory? subcategory,
  }) => searchFor('', category: category, subcategory: subcategory);

  static String compareIds(List<String> ids) => Uri(
    path: compare,
    queryParameters: ids.isEmpty ? null : {'ids': ids.join(',')},
  ).toString();

  /// Opens the Outfit Builder with a piece already on the model.
  static String outfitWith(String pieceId) =>
      Uri(path: outfit, queryParameters: {'add': pieceId}).toString();

  /// Opens the Outfit Builder wearing a whole look.
  static String outfitLook(List<String> pieceIds) => Uri(
    path: outfit,
    queryParameters: {'look': pieceIds.join(',')},
  ).toString();
}

/// The browser-tab title for [uri], in the language of [l]. [productTitle]
/// looks up a product's name for product pages.
String pageTitleFor(
  AppLocalizations l,
  Uri uri, {
  String? Function(String id)? productTitle,
}) {
  const brand = 'OnePress';
  final segments = uri.pathSegments;
  final path = uri.path;

  String? page;
  if (path == Routes.home || path == Routes.splash || path.isEmpty) {
    return l.titleHome;
  } else if (segments.length == 2 && segments.first == 'product') {
    page =
        productTitle?.call(Uri.decodeComponent(segments[1])) ?? l.titleProduct;
  } else if (path == Routes.search) {
    final q = uri.queryParameters['q']?.trim() ?? '';
    final category = ProductCategory.values
        .asNameMap()[uri.queryParameters['category']];
    final sub = Subcategory.fromSlug(category, uri.queryParameters['sub']);
    page = q.isNotEmpty
        ? l.titleQuery(q)
        : sub != null
        ? l.titleSubcategoryInCategory(
            _subcategoryName(l, sub),
            _categoryName(l, category!),
          )
        : category != null
        ? l.titleShopCategory(_categoryName(l, category))
        : l.navSearch;
  } else {
    page = switch (path) {
      Routes.login => l.titleLogIn,
      Routes.outfit => l.navOutfitBuilder,
      Routes.account => l.navAccount,
      Routes.saved => l.navSaved,
      Routes.compare => l.titleComparePrices,
      Routes.gallery => l.titleDesignSystem,
      Routes.about => l.navAbout,
      Routes.contact => l.navContact,
      Routes.privacy => l.navPrivacyPolicy,
      Routes.terms => l.navTermsOfUse,
      Routes.affiliateDisclosure => l.navAffiliateDisclosure,
      Routes.faq => l.siteFaq,
      _ => l.titleNotFound,
    };
  }
  return '$page | $brand';
}

String _categoryName(AppLocalizations l, ProductCategory c) => switch (c) {
  ProductCategory.women => l.catWomen,
  ProductCategory.men => l.catMen,
  ProductCategory.tech => l.catTech,
  ProductCategory.home => l.catHome,
};

String _subcategoryName(AppLocalizations l, Subcategory s) => switch (s) {
  Subcategory.womenDresses => l.subWomenDresses,
  Subcategory.womenJeans => l.subWomenJeans,
  Subcategory.womenActivewear => l.subWomenActivewear,
  Subcategory.womenHandbags => l.subWomenHandbags,
  Subcategory.womenShoes => l.subWomenShoes,
  Subcategory.womenCoats => l.subWomenCoats,
  Subcategory.womenSwimwear => l.subWomenSwimwear,
  Subcategory.womenBeauty => l.subWomenBeauty,
  Subcategory.womenClothing => l.subWomenClothing,
  Subcategory.womenAccessories => l.subWomenAccessories,
  Subcategory.menJeans => l.subMenJeans,
  Subcategory.menShirts => l.subMenShirts,
  Subcategory.menOvershirts => l.subMenOvershirts,
  Subcategory.menSportswear => l.subMenSportswear,
  Subcategory.menShoes => l.subMenShoes,
  Subcategory.menWatches => l.subMenWatches,
  Subcategory.menAccessories => l.subMenAccessories,
  Subcategory.menGrooming => l.subMenGrooming,
  Subcategory.menCoats => l.subMenCoats,
  Subcategory.menClothing => l.subMenClothing,
  Subcategory.techAudio => l.subTechAudio,
  Subcategory.techSmartwatches => l.subTechSmartwatches,
  Subcategory.techPhoneAccessories => l.subTechPhoneAccessories,
  Subcategory.techChargers => l.subTechChargers,
  Subcategory.techSpeakers => l.subTechSpeakers,
  Subcategory.techGadgets => l.subTechGadgets,
  Subcategory.homeLamps => l.subHomeLamps,
  Subcategory.homeBedding => l.subHomeBedding,
  Subcategory.homeKitchen => l.subHomeKitchen,
  Subcategory.homeStorage => l.subHomeStorage,
  Subcategory.homeDecor => l.subHomeDecor,
  Subcategory.homeOutdoor => l.subHomeOutdoor,
};

/// Opens a product's own page (`/product/<id>`), wherever it was tapped.
/// Clothing can be tried on from there with "Try it on the model".
void openProduct(BuildContext context, Product product) {
  context.push(Routes.product(product.id));
}

List<String> _idList(String? raw, {int max = 3}) => (raw ?? '')
    .split(',')
    .map((id) => id.trim())
    .where((id) => id.isNotEmpty)
    .take(max)
    .toList();

/// Loads every page that downloads on demand. Only the web splits its code;
/// on phones it is all in the app already, so main() calls this first and
/// those pages then open without a loading frame.
Future<void> loadAllPages() => Future.wait([
  outfit.loadLibrary(),
  compare.loadLibrary(),
  login.loadLibrary(),
  info.loadLibrary(),
  campaign.loadLibrary(),
  gallery.loadLibrary(),
]).then((_) => DeferredPage.markAllLoaded());

final routerProvider = Provider<GoRouter>((ref) {
  // context.push (product pages, Compare) updates the address bar too, so
  // every page has its own link that survives a refresh and can be shared,
  // and the browser's Back button returns to the page before.
  GoRouter.optionURLReflectsImperativeAPIs = true;
  // Heavy pages download on first use (see DeferredPage). Fetch the two
  // shoppers open most in the background once Home is showing.
  prefetchLikelyPages({
    'outfit': outfit.loadLibrary,
    'compare': compare.loadLibrary,
  });
  return GoRouter(
    // No splash screen: the app opens straight on the page in the address
    // bar. index.html shows the wordmark while the app downloads.
    initialLocation: Routes.home,
    routes: [
      // The five main tabs share the mobile bottom navigation.
      ShellRoute(
        builder: (context, state, child) =>
            AppShell(location: state.uri.path, child: child),
        routes: [
          GoRoute(
            path: Routes.home,
            name: 'home',
            pageBuilder: (context, state) =>
                fadeSlidePage(state, const HomeScreen()),
          ),
          GoRoute(
            path: Routes.search,
            name: 'search',
            // Searching for a category's name ("Women") opens that category.
            redirect: (context, state) {
              final named = ProductSearch.categoryFor(
                state.uri.queryParameters['q'] ?? '',
              );
              return named == null ? null : Routes.searchCategory(named);
            },
            pageBuilder: (context, state) {
              final params = state.uri.queryParameters;
              final category = ProductCategory.values
                  .asNameMap()[params['category']];
              return fadeSlidePage(
                state,
                SearchScreen(
                  query: params['q'] ?? '',
                  category: category,
                  subcategory: Subcategory.fromSlug(category, params['sub']),
                ),
              );
            },
          ),
          GoRoute(
            path: Routes.outfit,
            name: 'outfit',
            pageBuilder: (context, state) => fadeSlidePage(
              state,
              DeferredPage(
                name: 'outfit',
                load: outfit.loadLibrary,
                builder: (_) => outfit.OutfitBuilderScreen(
                  initialPieceId: state.uri.queryParameters['add'],
                  initialLookIds: _idList(state.uri.queryParameters['look']),
                ),
              ),
            ),
          ),
          GoRoute(
            path: Routes.saved,
            name: 'saved',
            pageBuilder: (context, state) =>
                fadeSlidePage(state, const SavedScreen()),
          ),
          GoRoute(
            path: Routes.account,
            name: 'account',
            pageBuilder: (context, state) =>
                fadeSlidePage(state, const AccountScreen()),
          ),
        ],
      ),
      GoRoute(path: Routes.splash, redirect: (context, state) => Routes.home),
      GoRoute(
        path: Routes.login,
        name: 'login',
        pageBuilder: (context, state) => fadeSlidePage(
          state,
          DeferredPage(
            name: 'login',
            load: login.loadLibrary,
            builder: (_) => login.LoginScreen(),
          ),
        ),
      ),
      GoRoute(
        path: Routes.productPattern,
        name: 'product',
        pageBuilder: (context, state) => fadeSlidePage(
          state,
          ProductScreen(productId: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: Routes.compare,
        name: 'compare',
        pageBuilder: (context, state) => fadeSlidePage(
          state,
          DeferredPage(
            name: 'compare',
            load: compare.loadLibrary,
            builder: (_) => compare.CompareScreen(
              productIds: _idList(state.uri.queryParameters['ids']),
            ),
          ),
        ),
      ),
      for (final (path, page) in <(String, Widget Function())>[
        (Routes.about, () => info.AboutScreen()),
        (Routes.contact, () => info.ContactScreen()),
        (Routes.privacy, () => info.PrivacyScreen()),
        (Routes.terms, () => info.TermsScreen()),
        (Routes.affiliateDisclosure, () => info.AffiliateDisclosureScreen()),
        (Routes.faq, () => info.FaqScreen()),
      ])
        GoRoute(
          path: path,
          pageBuilder: (context, state) => fadeSlidePage(
            state,
            DeferredPage(
              name: 'info',
              load: info.loadLibrary,
              builder: (_) => page(),
            ),
          ),
        ),
      GoRoute(
        path: '/c/:slug',
        pageBuilder: (context, state) => fadeSlidePage(
          state,
          DeferredPage(
            name: 'campaign',
            load: campaign.loadLibrary,
            builder: (_) =>
                campaign.CampaignScreen(slug: state.pathParameters['slug']!),
          ),
        ),
      ),
      // The admin panel: not linked from the shop, and downloaded only when
      // someone opens it. Every /admin address goes to AdminRoot, which
      // checks the account's role before showing anything.
      for (final path in const ['/admin', '/admin/:a', '/admin/:a/:b'])
        GoRoute(
          path: path,
          pageBuilder: (context, state) => NoTransitionPage(
            key: const ValueKey('admin'),
            child: DeferredPage(
              name: 'admin',
              load: admin.loadLibrary,
              builder: (_) => admin.AdminRoot(uri: state.uri),
            ),
          ),
        ),
      GoRoute(
        path: Routes.gallery,
        name: 'gallery',
        // A developer page (components with drawn products): not part of
        // the live site, so release builds send visitors home.
        redirect: (context, state) => kReleaseMode ? Routes.home : null,
        pageBuilder: (context, state) => fadeSlidePage(
          state,
          DeferredPage(
            name: 'gallery',
            load: gallery.loadLibrary,
            builder: (_) => gallery.GalleryScreen(),
          ),
        ),
      ),
    ],
    errorPageBuilder: (context, state) =>
        fadeSlidePage(state, NotFoundScreen(location: state.uri.toString())),
  );
});
