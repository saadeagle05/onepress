// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get accountEyebrow => 'Account';

  @override
  String get accountTitleDesktop => 'Account and settings';

  @override
  String get accountTitle => 'Account';

  @override
  String get accountGuestName => 'Guest';

  @override
  String get accountShopperName => 'Shopper';

  @override
  String get accountBrowsingAsGuest => 'Browsing as a guest';

  @override
  String get accountYourStyle => 'Your style';

  @override
  String get accountLogInOrCreate => 'Log in or create account';

  @override
  String get accountEditProfile => 'Edit profile';

  @override
  String get accountGroupAccount => 'Account';

  @override
  String get accountPersonalDetails => 'Personal details';

  @override
  String get accountLogInToAddDetails => 'Log in to add your details';

  @override
  String get accountPreferences => 'Preferences';

  @override
  String accountSizesSummary(String clothing, String shoe) {
    return 'Size $clothing · Shoes EU $shoe';
  }

  @override
  String get accountPreferredStores => 'Preferred stores';

  @override
  String get accountGroupNotifications => 'Notifications';

  @override
  String get accountPriceDropAlerts => 'Price-drop alerts';

  @override
  String get accountPriceDropAlertsSubtitle =>
      'Tell me when saved items get cheaper';

  @override
  String get accountAlertsNeedEmail =>
      'We need somewhere to send your alerts. Log in, or leave your email and we’ll tell you when a saved item gets cheaper.';

  @override
  String get accountAlertsTurnOn => 'Turn on alerts';

  @override
  String get accountAlertsLogIn => 'Log in instead';

  @override
  String get accountPriceDropAlertsOn => 'Price-drop alerts on';

  @override
  String get accountPriceDropAlertsOff => 'Price-drop alerts off';

  @override
  String get accountGroupAppearance => 'Appearance';

  @override
  String get accountDarkMode => 'Dark mode';

  @override
  String get accountDarkModeSubtitle => 'Easier on the eyes at night';

  @override
  String get accountLanguage => 'Language';

  @override
  String get accountGroupSupport => 'Support';

  @override
  String get accountHelp => 'Help';

  @override
  String get accountHelpSubtitle => 'Payments, delivery and returns';

  @override
  String get accountContactUs => 'Contact us';

  @override
  String get accountContactUsSubtitle => 'We reply within two working days';

  @override
  String get accountAboutOnePress => 'About OnePress';

  @override
  String get accountAboutSubtitle => 'How it works and how we’re paid';

  @override
  String get accountGroupLegal => 'Legal';

  @override
  String get accountPrivacyPolicy => 'Privacy Policy';

  @override
  String get accountTermsOfUse => 'Terms of Use';

  @override
  String get accountAffiliateDisclosure => 'Affiliate disclosure';

  @override
  String get accountLogIn => 'Log in';

  @override
  String get accountLogOut => 'Log out';

  @override
  String get accountDetailsUpdated => 'Details updated';

  @override
  String get accountName => 'Name';

  @override
  String get accountEmail => 'Email';

  @override
  String get accountSaveChanges => 'Save changes';

  @override
  String get accountSizesIntro =>
      'We’ll pre-select these sizes on product pages.';

  @override
  String get accountClothingSize => 'Clothing size';

  @override
  String get accountShoeSize => 'Shoe size (EU)';

  @override
  String get accountStoresIntro =>
      'Search and compare prices from these stores. Keep at least one on.';

  @override
  String get accountKeepOneStore => 'Keep at least one store on.';

  @override
  String get accountFaqPayQuestion => 'Where do I pay?';

  @override
  String get accountFaqPayAnswer =>
      'On the store’s own site. OnePress finds the item and the best price, then the “Buy on …” button opens Amazon.com.tr, Trendyol or Shein to check out.';

  @override
  String get accountFaqMoneyQuestion => 'How does OnePress make money?';

  @override
  String get accountFaqMoneyAnswer =>
      'Stores may pay us a small commission when you buy through our links. It never changes the price you pay.';

  @override
  String get accountFaqAlertsQuestion => 'How do price-drop alerts work?';

  @override
  String get accountFaqAlertsAnswer =>
      'Save an item with the heart. If its price drops at any of the three stores, we’ll let you know.';

  @override
  String get accountFaqReturnsQuestion => 'Returns and delivery';

  @override
  String get accountFaqReturnsAnswer =>
      'Each store handles its own delivery and returns. Check the store’s policy before you buy.';

  @override
  String get loginErrorNameEmpty => 'Enter your name.';

  @override
  String get loginErrorEmailEmpty => 'Enter your email address.';

  @override
  String get loginErrorEmailInvalid =>
      'That email doesn’t look right. Check it and try again.';

  @override
  String get loginErrorPasswordEmpty => 'Enter your password.';

  @override
  String get loginErrorPasswordShort => 'Use at least 8 characters.';

  @override
  String get authErrorWrongCredentials =>
      'That email and password don’t match. Check them and try again.';

  @override
  String get authErrorEmailInUse =>
      'There’s already an account with this email. Log in instead.';

  @override
  String get authErrorWeakPassword =>
      'That password is too easy to guess. Try a longer one.';

  @override
  String get authErrorTooManyRequests =>
      'Too many tries. Wait a moment, then try again.';

  @override
  String get authErrorNetwork =>
      'No connection. Check your internet and try again.';

  @override
  String get authErrorDisabled =>
      'This account has been turned off. Contact support for help.';

  @override
  String get authErrorUnknown => 'Something went wrong. Please try again.';

  @override
  String get loginContinueWithGoogle => 'Continue with Google';

  @override
  String get authErrorGoogleUnavailable =>
      'Google sign-in isn’t available right now. Use your email instead.';

  @override
  String loginWelcome(String name) {
    return 'Welcome, $name.';
  }

  @override
  String get loginHeroTitleSplit => 'Your whole look,\none press away.';

  @override
  String get loginHeroBodySplit =>
      'Search Amazon.com.tr, Trendyol and Shein in one place, dress the model and buy the whole look.';

  @override
  String get loginHeroTitle => 'Your whole look, one press away.';

  @override
  String get loginHeroBody => 'Amazon.com.tr, Trendyol and Shein in one place.';

  @override
  String get loginSwitchToLightMode => 'Switch to light mode';

  @override
  String get loginSwitchToDarkMode => 'Switch to dark mode';

  @override
  String get loginSkip => 'Skip';

  @override
  String get loginSkipForNow => 'Skip for now';

  @override
  String loginWelcomeNew(String name) {
    return 'Welcome to OnePress, $name.';
  }

  @override
  String loginWelcomeBack(String name) {
    return 'Welcome back, $name.';
  }

  @override
  String get loginResetTitle => 'Reset your password';

  @override
  String loginResetSent(String email) {
    return 'Reset link sent to $email.';
  }

  @override
  String get loginEyebrowNew => 'New to OnePress';

  @override
  String get loginEyebrowWelcomeBack => 'Welcome back';

  @override
  String get loginTitleSignUp => 'Create your account.';

  @override
  String get loginTitleLogIn => 'Log in to OnePress.';

  @override
  String get loginIntroSignUp =>
      'Save looks, get price-drop alerts and pick up where you left off on any device.';

  @override
  String get loginIntroLogIn =>
      'Your saved looks and price alerts are waiting.';

  @override
  String get loginName => 'Name';

  @override
  String get loginNameHint => 'What should we call you?';

  @override
  String get loginEmail => 'Email';

  @override
  String get loginEmailHint => 'you@example.com';

  @override
  String get loginPassword => 'Password';

  @override
  String get loginPasswordHintNew => 'At least 8 characters';

  @override
  String get loginPasswordHint => 'Your password';

  @override
  String get loginTabLogIn => 'Log in';

  @override
  String get loginTabSignUp => 'Create account';

  @override
  String get loginForgotPassword => 'Forgot password?';

  @override
  String get loginSubmitSignUp => 'Create account';

  @override
  String get loginSubmitLogIn => 'Log in';

  @override
  String get loginContinueAsGuest => 'Continue as guest';

  @override
  String get loginLegalPrefix => 'By continuing you agree to the OnePress ';

  @override
  String get loginLegalTerms => 'Terms of Use';

  @override
  String get loginLegalAnd => ' and ';

  @override
  String get loginLegalPrivacy => 'Privacy Policy';

  @override
  String get loginLegalSuffix => '. ';

  @override
  String get loginLegalStoreSite =>
      'Every purchase happens on the store’s own site.';

  @override
  String get loginAdminLink => 'Admin sign-in';

  @override
  String get loginResetIntro =>
      'Enter the email you signed up with and we’ll send you a link to set a new password.';

  @override
  String get loginSendResetLink => 'Send reset link';

  @override
  String get loginModelIllustration =>
      'Illustration of a model wearing a complete look';

  @override
  String get savedLoadErrorTitle => 'Couldn’t load your saved items';

  @override
  String get savedLoadErrorMessage => 'Check your connection and try again.';

  @override
  String get savedTryAgain => 'Try again';

  @override
  String get savedEyebrow => 'Your list';

  @override
  String get savedTitle => 'Saved';

  @override
  String savedItemsTab(int count) {
    return 'Items ($count)';
  }

  @override
  String savedLooksTab(int count) {
    return 'Looks ($count)';
  }

  @override
  String get savedItemsEmptyTitle => 'Nothing saved yet';

  @override
  String get savedItemsEmptyMessage =>
      'Tap the heart on anything you like. We’ll keep it here and tell you when the price drops.';

  @override
  String get savedStartBrowsing => 'Start browsing';

  @override
  String savedPriceDropBanner(int count, String savings) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items dropped in price. You’d save $savings buying now.',
      one: '$count item dropped in price. You’d save $savings buying now.',
    );
    return '$_temp0';
  }

  @override
  String savedItemsSummary(int count, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items · cheapest total $total',
      one: '$count item · cheapest total $total',
    );
    return '$_temp0';
  }

  @override
  String get savedCompare => 'Compare';

  @override
  String savedRemoveItem(String title) {
    return 'Remove $title from Saved';
  }

  @override
  String get savedRemovedToast => 'Removed from Saved.';

  @override
  String get savedUndo => 'Undo';

  @override
  String get savedLooksEmptyTitle => 'No saved looks yet';

  @override
  String get savedLooksEmptyMessage =>
      'Dress the model in the Outfit Builder and tap Save look. Your looks will wait for you here.';

  @override
  String get savedOpenOutfitBuilder => 'Open Outfit Builder';

  @override
  String savedDeleteLook(String name) {
    return 'Delete $name';
  }

  @override
  String savedLookDeleted(String name) {
    return '$name deleted.';
  }

  @override
  String savedLookFromStores(String stores) {
    return 'from $stores';
  }

  @override
  String get savedOpenLook => 'Open look';

  @override
  String get splashSemanticLabel => 'OnePress. Shopping in one press.';

  @override
  String get splashTagline => 'Shopping in one press.';

  @override
  String get notFoundTitle => 'We couldn’t find that page';

  @override
  String get notFoundMessage =>
      'The link may be old or mistyped. Search for what you wanted, or start again from the home page.';

  @override
  String get notFoundGoHome => 'Go to home';

  @override
  String get notFoundSearchProducts => 'Search products';

  @override
  String get admLoading => 'Loading…';

  @override
  String get admErrorTitle => 'Something went wrong';

  @override
  String get admErrorMessage =>
      'We couldn\'t load this. Check your connection and try again.';

  @override
  String get admErrorDeniedTitle => 'You don\'t have access';

  @override
  String get admErrorDeniedMessage =>
      'Your role doesn\'t allow this. Ask an owner if you need it.';

  @override
  String admErrorWithDetail(String detail) {
    return 'Couldn\'t save: $detail';
  }

  @override
  String get admCancel => 'Cancel';

  @override
  String get admDelete => 'Delete';

  @override
  String get admSaved => 'Saved';

  @override
  String get admMissing => 'missing';

  @override
  String get admPickDate => 'Pick a date';

  @override
  String get admClear => 'Clear';

  @override
  String get admColumns => 'Columns';

  @override
  String get admDone => 'Done';

  @override
  String get admSearchTable => 'Search…';

  @override
  String get admExportCsv => 'Export CSV';

  @override
  String admSelectedCount(int count) {
    return '$count selected';
  }

  @override
  String get admClearSelection => 'Clear selection';

  @override
  String get admEmptyTitle => 'Nothing here yet';

  @override
  String get admEmptyMessage =>
      'When there is something to show, it will appear here.';

  @override
  String admNoMatches(String query) {
    return 'Nothing matches “$query”.';
  }

  @override
  String admPageRange(String from, String to, String total) {
    return '$from–$to of $total';
  }

  @override
  String get admPrevPage => 'Previous page';

  @override
  String get admNextPage => 'Next page';

  @override
  String get admPanelTitle => 'Admin';

  @override
  String get admNavOverview => 'Overview';

  @override
  String get admNavDashboard => 'Dashboard';

  @override
  String get admNavReports => 'Reports';

  @override
  String get admNavCatalog => 'Catalog';

  @override
  String get admNavProducts => 'Products';

  @override
  String get admNavCategories => 'Categories';

  @override
  String get admNavCollections => 'Collections';

  @override
  String get admNavBrands => 'Brands';

  @override
  String get admNavContent => 'Content';

  @override
  String get admNavHome => 'Home page';

  @override
  String get admNavPages => 'Pages';

  @override
  String get admNavSeo => 'SEO';

  @override
  String get admNavTranslations => 'Translations';

  @override
  String get admNavMarketing => 'Marketing';

  @override
  String get admNavCoupons => 'Deals & coupons';

  @override
  String get admNavCampaigns => 'Campaigns';

  @override
  String get admNavNewsletter => 'Newsletter';

  @override
  String get admNavNotifications => 'Notifications';

  @override
  String get admNavStoresGroup => 'Stores';

  @override
  String get admNavStores => 'Stores & sync';

  @override
  String get admNavEarnings => 'Clicks & earnings';

  @override
  String get admNavSyncLogs => 'Sync logs';

  @override
  String get admNavPeople => 'People';

  @override
  String get admNavUsers => 'Users';

  @override
  String get admNavLogins => 'Login history';

  @override
  String get admNavSupport => 'Support inbox';

  @override
  String get admNavTeam => 'Admin team';

  @override
  String get admNavSystem => 'System';

  @override
  String get admNavSettings => 'Settings';

  @override
  String get admNavAudit => 'Audit log';

  @override
  String get admExpandMenu => 'Expand menu';

  @override
  String get admCollapseMenu => 'Collapse menu';

  @override
  String get admOpenMenu => 'Open menu';

  @override
  String get admSignedOutIdle =>
      'You were signed out after 30 minutes without activity.';

  @override
  String get admSearchProducts => 'Search products…';

  @override
  String get admLanguage => 'Language';

  @override
  String get admLightMode => 'Light mode';

  @override
  String get admDarkMode => 'Dark mode';

  @override
  String get admNotifications => 'Notifications';

  @override
  String get admNoNotifications => 'Nothing needs you right now.';

  @override
  String get admAlertNewMessage => 'New support message';

  @override
  String get admAlertSyncError => 'Sync error';

  @override
  String get admProfileMenu => 'Your account';

  @override
  String get admTwoStep => 'Two-step verification';

  @override
  String get admOpenShop => 'Open the shop';

  @override
  String get admSignOut => 'Sign out';

  @override
  String get admRoleOwner => 'Owner';

  @override
  String get admRoleManager => 'Manager';

  @override
  String get admRoleEditor => 'Editor';

  @override
  String get admRoleSupport => 'Support';

  @override
  String get admRoleViewer => 'Viewer';

  @override
  String get admLoginTitle => 'Admin sign-in';

  @override
  String get admLoginSubtitle => 'For the OnePress team only.';

  @override
  String get admLoginWrong => 'That email and password don\'t match.';

  @override
  String get admLoginTooMany => 'Too many attempts. Try again in 15 minutes.';

  @override
  String admLoginLockedUntil(String time) {
    return 'This account is locked after too many failed attempts. Try again after $time.';
  }

  @override
  String get admLoginNotAdmin => 'This account has no admin access.';

  @override
  String get admLoginBadCode =>
      'That code isn\'t right. Check your authenticator app and try again.';

  @override
  String get admLoginNetwork =>
      'No connection. Check your internet and try again.';

  @override
  String get admLoginUnknown => 'Sign-in didn\'t work. Please try again.';

  @override
  String get admLoginNeedMfa => 'Please sign in again with your two-step code.';

  @override
  String get admMfaEnterCode =>
      'Enter the 6-digit code from your authenticator app.';

  @override
  String get admMfaCode => '6-digit code';

  @override
  String get admMfaNoApp =>
      'This account uses a second step this panel doesn\'t support yet. Ask an owner to reset it.';

  @override
  String get admVerify => 'Verify';

  @override
  String get admEmail => 'Email';

  @override
  String get admPassword => 'Password';

  @override
  String get admSignIn => 'Sign in';

  @override
  String get admMfaRequiredTitle => 'Set up two-step verification';

  @override
  String get admMfaIntro =>
      'Owners and managers sign in with a password and a code from an authenticator app (Google Authenticator, Microsoft Authenticator, 1Password…). It keeps the shop safe even if a password leaks.';

  @override
  String get admMfaStart => 'Show the QR code';

  @override
  String get admMfaScan =>
      'Scan this code with your authenticator app, then type the 6-digit code it shows.';

  @override
  String get admMfaKeyInstead =>
      'Can\'t scan? Type this key into the app instead:';

  @override
  String get admMfaDone => 'Two-step verification is on';

  @override
  String get admMfaSignInAgain =>
      'Sign in again to finish: this time you\'ll be asked for the code.';

  @override
  String get admMfaRecentLogin =>
      'For safety, sign out and in again, then set up two-step verification straight away.';

  @override
  String get admMfaNotEnabled =>
      'Authenticator apps aren\'t switched on for this project yet. See \"Two-step verification\" in the README admin guide.';

  @override
  String get admCopy => 'Copy';

  @override
  String get admNotFoundTitle => 'Page not found';

  @override
  String get admNotFoundMessage =>
      'This admin page doesn\'t exist. Pick one from the menu.';

  @override
  String get admLast7Days => 'Last 7 days';

  @override
  String get admLast30Days => 'Last 30 days';

  @override
  String get admLast90Days => 'Last 90 days';

  @override
  String get admCustomRange => 'Custom range…';

  @override
  String get admUnknown => 'Unknown';

  @override
  String get admDevicePhone => 'Phone';

  @override
  String get admDeviceTablet => 'Tablet';

  @override
  String get admDeviceComputer => 'Computer';

  @override
  String get admUnisex => 'Unisex';

  @override
  String get admRefreshed => 'Numbers updated';

  @override
  String get admVisitorsNow => 'Visitors now';

  @override
  String get admVisitorsNowNote => 'On the site in the last 5 minutes';

  @override
  String get admVisitorsTodayWeekMonth => 'Visitors today';

  @override
  String admWeekMonth(String week, String month) {
    return '7 days: $week · 30 days: $month';
  }

  @override
  String get admTotalUsers => 'Registered users';

  @override
  String admNewThisWeek(String count) {
    return '$count new this week';
  }

  @override
  String get admTotalProducts => 'Products';

  @override
  String get admOutOfStock => 'Out of stock';

  @override
  String get admBuyClicks => '“Buy on store” clicks today';

  @override
  String admLast7And30(String week, String month) {
    return '7 days: $week · 30 days: $month';
  }

  @override
  String get admEstimatedEarnings => 'Estimated earnings';

  @override
  String get admForSelectedRange => 'For the selected dates';

  @override
  String get admLastPriceSync => 'Last price sync';

  @override
  String get admNever => 'Never';

  @override
  String get admNoSyncErrors => 'No errors';

  @override
  String admSyncErrorsIn(String stores) {
    return 'Errors: $stores';
  }

  @override
  String get admDate => 'Date';

  @override
  String get admVisitors => 'Visitors';

  @override
  String get admSignups => 'Sign-ups';

  @override
  String get admSearches => 'Searches';

  @override
  String get admSummary => 'Summary';

  @override
  String get admMetric => 'Metric';

  @override
  String get admValue => 'Value';

  @override
  String get admClicksPerStore => 'Clicks per store';

  @override
  String get admStore => 'Store';

  @override
  String get admTopProducts => 'Top 10 clicked products';

  @override
  String get admProduct => 'Product';

  @override
  String get admTopSearches => 'Top searches';

  @override
  String get admSearch => 'Search';

  @override
  String get admCount => 'Count';

  @override
  String get admDashboardSubtitle =>
      'How the shop is doing. Numbers update every 30 minutes.';

  @override
  String get admRefresh => 'Refresh';

  @override
  String get admExport => 'Export';

  @override
  String get admExportPdf => 'Export PDF';

  @override
  String get admVisitorsAndSignups => 'Visitors and sign-ups';

  @override
  String get admNoDataYet => 'No data for these dates yet.';

  @override
  String get admTopCategories => 'Top categories (by clicks)';

  @override
  String get admVisitsByCountry => 'Visits by country';

  @override
  String get admVisitsByDevice => 'Visits by device';

  @override
  String admAttnSyncErrors(String stores) {
    return 'Price sync failed for $stores';
  }

  @override
  String admAttnNoImages(String count) {
    return '$count products have no picture';
  }

  @override
  String admAttnNoTranslations(String count) {
    return '$count products are missing translations';
  }

  @override
  String admAttnBrokenLinks(String count) {
    return '$count store links look broken';
  }

  @override
  String admAttnFeaturedOut(String count) {
    return '$count featured products are out of stock everywhere';
  }

  @override
  String admAttnSupport(String count) {
    return '$count new support messages';
  }

  @override
  String get admNeedsAttention => 'Needs attention';

  @override
  String get admAllGood => 'All good';

  @override
  String get admNothingToFix => 'Nothing needs fixing right now.';

  @override
  String get admAddProduct => 'Add product';

  @override
  String get admApply => 'Apply';

  @override
  String get admBrand => 'Brand';

  @override
  String get admCategory => 'Category';

  @override
  String get admDeleteDemo => 'Delete demo products';

  @override
  String admDeleteProductsTitle(int count) {
    return 'Delete $count products?';
  }

  @override
  String get admDeleteProductsMessage =>
      'They disappear from the shop at once. This can\'t be undone.';

  @override
  String get admDeleted => 'Deleted';

  @override
  String get admDemo => 'Demo';

  @override
  String get admDraft => 'Draft';

  @override
  String get admDuplicateFinder => 'Find duplicates';

  @override
  String get admFeatured => 'Featured';

  @override
  String get admGender => 'For';

  @override
  String get admImage => 'Picture';

  @override
  String get admImportCsv => 'Import CSV';

  @override
  String get admInStock => 'In stock';

  @override
  String get admLinkChecker => 'Check store links';

  @override
  String get admLowestPrice => 'Lowest price';

  @override
  String get admMakeFeatured => 'Feature';

  @override
  String get admMissingData => 'Missing data';

  @override
  String get admMissingImage => 'No picture';

  @override
  String get admMissingPrice => 'No price';

  @override
  String get admMissingTranslation => 'Missing translation';

  @override
  String get admMoreTools => 'More tools';

  @override
  String get admName => 'Name';

  @override
  String get admNo => 'No';

  @override
  String get admNoDemoProducts => 'There are no demo products.';

  @override
  String get admNoProductsMessage =>
      'Add your first product, or import a spreadsheet.';

  @override
  String get admNoProductsTitle => 'No products yet';

  @override
  String get admProductsSubtitle =>
      'Everything in the catalogue, published and drafts.';

  @override
  String get admPublish => 'Publish';

  @override
  String get admPublished => 'Published';

  @override
  String admResultsFor(String query) {
    return 'Results for “$query”';
  }

  @override
  String get admSetCategory => 'Set category';

  @override
  String get admStatus => 'Status';

  @override
  String get admStock => 'Stock';

  @override
  String get admStores => 'Stores';

  @override
  String get admSubcategory => 'Category';

  @override
  String get admUnfeature => 'Unfeature';

  @override
  String get admUnpublish => 'Unpublish';

  @override
  String get admUpdated => 'Updated';

  @override
  String get admYes => 'Yes';

  @override
  String get admAddPictureLink => 'Add a picture link';

  @override
  String get admAffiliateLink => 'Affiliate link';

  @override
  String get admBack => 'Back';

  @override
  String get admBasics => 'Basics';

  @override
  String get admCantPublishYet => 'Not ready to publish';

  @override
  String get admClose => 'Close';

  @override
  String get admColorHex => 'Colour (hex)';

  @override
  String get admDeleteProductTitle => 'Delete this product?';

  @override
  String get admDemoHelp =>
      'Sample product for testing. “Delete demo products” removes all of them at once.';

  @override
  String get admDemoProduct => 'Demo product';

  @override
  String get admDescription => 'Description';

  @override
  String get admDraftSaved => 'Draft saved. Shoppers can\'t see it.';

  @override
  String get admFeaturedHelp => 'Shown in the home page\'s featured row.';

  @override
  String get admGarmentType => 'Garment type';

  @override
  String admLastChecked(String time) {
    return 'Price last checked: $time';
  }

  @override
  String get admLayer => 'Layer on the model';

  @override
  String get admLivePreview => 'Live preview';

  @override
  String get admMainPicture => 'Main';

  @override
  String get admMerchandising => 'Merchandising';

  @override
  String get admMetaDescription => 'Meta description';

  @override
  String get admMetaTitle => 'Meta title';

  @override
  String get admModelPreview => 'The model wearing this product';

  @override
  String get admNeedCategory => 'Pick a category.';

  @override
  String get admNeedLink => 'Every store with a price needs its link.';

  @override
  String get admNeedName => 'Give it a name.';

  @override
  String get admNeedPrice => 'Add a price from at least one store.';

  @override
  String get admNewProduct => 'New product';

  @override
  String get admNoPicturesYet => 'No pictures yet.';

  @override
  String get admNoPriceHistory =>
      'Prices will be charted here after the first changes.';

  @override
  String get admOk => 'OK';

  @override
  String get admOldPriceTry => 'Old price (₺)';

  @override
  String get admOutfitBuilder => 'Outfit Builder';

  @override
  String get admOutfitHelp =>
      'How the drawn model wears this piece. Leave empty for things the model can\'t wear.';

  @override
  String get admPattern => 'Pattern';

  @override
  String get admPictureLink => 'Picture link';

  @override
  String get admPictures => 'Pictures';

  @override
  String get admPicturesHelp =>
      'Drag to reorder: the first picture is the main one. Uploads are turned into WebP automatically.';

  @override
  String get admPreviewNeeds =>
      'The preview appears once it has a category and a price.';

  @override
  String get admPreviewPage => 'Preview product page';

  @override
  String get admPriceHistory => 'Price history';

  @override
  String get admPriceTry => 'Price (₺)';

  @override
  String get admProductNotFound => 'This product doesn\'t exist any more.';

  @override
  String get admPublishedToast => 'Published. It\'s in the shop now.';

  @override
  String get admRemove => 'Remove';

  @override
  String get admSaveChanges => 'Save changes';

  @override
  String get admSaveDraft => 'Save draft';

  @override
  String get admSeo => 'SEO';

  @override
  String get admShowOnModel => 'Show on the model';

  @override
  String get admShowOnModelHelp =>
      'Lets shoppers try it on in the Outfit Builder.';

  @override
  String get admSlug => 'Address (slug)';

  @override
  String get admSlugHelp =>
      'Lower-case words with dashes, for example black-linen-shirt.';

  @override
  String admSoldAt(String store) {
    return 'Sold at $store';
  }

  @override
  String get admStoreOffers => 'Store offers';

  @override
  String get admTags => 'Tags';

  @override
  String get admTagsHelp => 'Separate with commas: summer, linen, office';

  @override
  String get admTrending => 'Trending';

  @override
  String get admTrendingScore => 'Trending score';

  @override
  String get admTrendingScoreHelp => 'Higher shows first in trending lists.';

  @override
  String get admUnsaved => 'unsaved changes';

  @override
  String get admUploadPictures => 'Upload pictures';

  @override
  String get admUploaded => 'Uploaded';

  @override
  String get admImportNoName => 'no name';

  @override
  String admImportBadCategory(String value) {
    return 'unknown category “$value”';
  }

  @override
  String admImportBadPrice(String store, String value) {
    return '$store price “$value” isn\'t a number';
  }

  @override
  String admImportNoLink(String store) {
    return '$store has a price but no link';
  }

  @override
  String get admImportNoPrice => 'no price from any store';

  @override
  String admImportBadColour(String value) {
    return 'colour “$value” isn\'t a hex code like #1E1E1E';
  }

  @override
  String admImportDone(int written, int skipped, int failed) {
    return 'Imported $written products. Skipped $skipped that already existed and $failed rows with problems.';
  }

  @override
  String get admRow => 'Row';

  @override
  String get admProblems => 'Problems';

  @override
  String get admImportTitle => 'Import products from CSV';

  @override
  String get admImportSubtitle =>
      'Add or update many products at once from a spreadsheet saved as CSV.';

  @override
  String get admImportStep1 => '1. Choose the file';

  @override
  String get admChooseCsv => 'Choose CSV file';

  @override
  String admImportFileRows(String file, int count) {
    return '$file: $count rows';
  }

  @override
  String get admImportTemplateHint =>
      'Start from tool/seed/products-template.csv to match every column automatically.';

  @override
  String get admImportStep2 => '2. Match the columns';

  @override
  String get admNotInFile => 'not in the file';

  @override
  String get admImportStep3 => '3. Check and import';

  @override
  String get admImportPublish => 'Publish straight away';

  @override
  String get admImportPublishHelp =>
      'Off: products arrive as drafts for you to check first.';

  @override
  String get admImportOverwrite => 'Update products that already exist';

  @override
  String get admImportOverwriteHelp =>
      'Rows with the id of an existing product change it; off skips them.';

  @override
  String admReadyRows(int count) {
    return '$count ready';
  }

  @override
  String admProblemRows(int count) {
    return '$count with problems';
  }

  @override
  String admImportRows(int count) {
    return 'Import $count products';
  }

  @override
  String get admDownloadErrorReport => 'Download error report';

  @override
  String get admMergeTitle => 'Merge these products?';

  @override
  String admMergeMessage(String name, int count) {
    return '“$name” keeps its details and gets the store offers and pictures of the other $count, which are then deleted.';
  }

  @override
  String get admMerge => 'Merge';

  @override
  String get admMerged => 'Merged';

  @override
  String get admDuplicatesSubtitle =>
      'The same product from different stores, listed twice. Keep one and its offers are combined.';

  @override
  String get admHowAlike => 'How alike the names must be';

  @override
  String get admNoDuplicates => 'No duplicates found';

  @override
  String get admNoDuplicatesMessage =>
      'Lower the slider to look for less similar names.';

  @override
  String get admKeepThis => 'Keep this one';

  @override
  String admLinksChecked(int checked, int broken, int blocked) {
    return 'Checked $checked links: $broken broken, $blocked blocked by the store.';
  }

  @override
  String get admLinkCheckerSubtitle =>
      'Opens every “Buy on store” link from our server. “Blocked” means the store refused a robot, not that the link is wrong.';

  @override
  String get admCheckAllLinks => 'Check all links';

  @override
  String get admNoLinkProblems => 'No links here';

  @override
  String get admNoLinkProblemsMessage => 'Run a check, or pick another status.';

  @override
  String get admLinkBroken => 'Broken';

  @override
  String get admLinkBlocked => 'Blocked';

  @override
  String get admLinkOk => 'Works';

  @override
  String get admHttpCode => 'Code';

  @override
  String get admLink => 'Link';

  @override
  String get admChecked => 'Checked';

  @override
  String get admAdd => 'Add';

  @override
  String get admDeleteItemTitle => 'Delete this?';

  @override
  String get admDeleteItemMessage =>
      'It disappears from the shop at once. This can\'t be undone.';

  @override
  String admAddItem(String item) {
    return 'Add $item';
  }

  @override
  String admEditItem(String item) {
    return 'Edit $item';
  }

  @override
  String get admSave => 'Save';

  @override
  String get admUpload => 'Upload';

  @override
  String get admAny => 'Any';

  @override
  String get admBrandsSubtitle => 'Brands and their logos.';

  @override
  String get admByRules => 'By rules';

  @override
  String get admCategoriesSubtitle =>
      'Drag to change the order in the shop. Names change in all five languages at once.';

  @override
  String get admCategoryNames => 'Names in every language';

  @override
  String get admChooseProducts => 'Choose products';

  @override
  String get admCollection => 'collection';

  @override
  String get admCollectionsSubtitle =>
      'Product sets for the home page, chosen by hand or filled by rules.';

  @override
  String admDoneCount(int count) {
    return 'Done ($count)';
  }

  @override
  String get admFeaturedOnly => 'Featured products only';

  @override
  String get admHidden => 'Hidden';

  @override
  String get admHideInShop => 'Hide in the shop';

  @override
  String get admIcon => 'Icon';

  @override
  String get admLogo => 'Logo';

  @override
  String get admManual => 'Chosen by hand';

  @override
  String get admMaxPrice => 'Highest price (₺)';

  @override
  String get admMaxProducts => 'Most products';

  @override
  String get admMode => 'How products are chosen';

  @override
  String get admNeedTitle => 'Give it a title.';

  @override
  String get admNoProductsChosen => 'No products chosen yet.';

  @override
  String get admOnSaleOnly => 'On sale only';

  @override
  String get admOrder => 'Order';

  @override
  String get admProductMissing => 'No longer in the catalogue';

  @override
  String get admRulesHelp =>
      'Products matching all of these, cheapest first. The list updates each time you save.';

  @override
  String get admShowInShop => 'Show in the shop';

  @override
  String get admShowOnHome => 'Show on the home page';

  @override
  String get admShown => 'Shown';

  @override
  String get admSubtitle => 'Subtitle';

  @override
  String get admTag => 'Tag';

  @override
  String get admTitle => 'Title';

  @override
  String get admWebsite => 'Website';

  @override
  String get admAddBanner => 'Add banner';

  @override
  String get admAddressSlug => 'Web address';

  @override
  String get admAddressSlugHelp =>
      'Letters, numbers and dashes. The page opens at /c/ followed by this. It can\'t be changed later.';

  @override
  String get admAllLanguages => 'All languages';

  @override
  String get admBanner => 'Banner';

  @override
  String get admBanners => 'Banners';

  @override
  String get admCampaign => 'campaign';

  @override
  String get admCampaignNeeds => 'Add a web address and an English title.';

  @override
  String get admCampaignsSubtitle =>
      'Landing pages with their own banner and products, shown between two dates.';

  @override
  String get admCode => 'Code';

  @override
  String get admConsentDate => 'Agreed on';

  @override
  String get admCoupon => 'coupon';

  @override
  String get admCouponNeedsCode => 'Add a code or a link.';

  @override
  String get admCouponShownHelp =>
      'Expired coupons are hidden in the shop automatically.';

  @override
  String get admCouponsSubtitle =>
      'Discount codes and deals from the stores. They hide themselves after the end date.';

  @override
  String get admDefaultOutfit => 'Outfit on the model';

  @override
  String get admDefaultOutfitHelp =>
      'What the model wears when someone opens the Outfit Builder for the first time. Pick one item per layer.';

  @override
  String get admDefaultOutfitHelpLabel => 'Products';

  @override
  String get admDeleteSubscribersMessage =>
      'Their sign-up and consent record will be removed permanently. To stop emails but keep the record, unsubscribe them instead.';

  @override
  String admDeleteSubscribersTitle(int count) {
    return 'Delete $count subscribers?';
  }

  @override
  String get admDownloadSitemap => 'Download sitemap.xml';

  @override
  String get admDownloaded => 'Downloaded';

  @override
  String get admEmailOn => 'Email messages on';

  @override
  String get admEmailOnHelp =>
      'Needs the Trigger Email extension (see the Admin guide).';

  @override
  String get admEnds => 'Ends';

  @override
  String get admExpired => 'Expired';

  @override
  String get admExpires => 'Expires';

  @override
  String get admFaq => 'FAQ';

  @override
  String get admFeaturedProducts => 'Featured products';

  @override
  String get admFeaturedProductsHelp =>
      'Shown in this order. If empty, products marked \"Featured\" are shown.';

  @override
  String get admHeroBody => 'Text';

  @override
  String get admHeroEyebrow => 'Small line above the title';

  @override
  String get admHeroMobileTitle => 'Title on phones';

  @override
  String get admHeroTexts => 'Top of the page';

  @override
  String get admHeroTitle => 'Title';

  @override
  String get admHomeSubtitle =>
      'What visitors see first. Changes appear in the shop as soon as you save.';

  @override
  String get admLanguages => 'Languages';

  @override
  String get admLive => 'Live';

  @override
  String get admMaxPerDay => 'Most messages per person per day';

  @override
  String get admMessageBody => 'Message';

  @override
  String get admMessageTitle => 'Heading';

  @override
  String get admMinDropPercent => 'Smallest price drop to notify (%)';

  @override
  String admMissingLangs(String langs) {
    return 'Missing: $langs';
  }

  @override
  String get admNewLast30 => 'New in 30 days';

  @override
  String get admNewsletterSubtitle =>
      'People who signed up for emails, with the date they agreed.';

  @override
  String get admNoBanners => 'No banners yet.';

  @override
  String get admNoSubscribers => 'No subscribers';

  @override
  String get admNoSubscribersHelp =>
      'Sign-ups from the shop\'s newsletter form will appear here.';

  @override
  String get admNoteBackInStock => 'Back in stock';

  @override
  String get admNotePriceDrop => 'Price drop';

  @override
  String get admNoteWeekly => 'Weekly deals email';

  @override
  String get admNoteWelcome => 'Newsletter welcome';

  @override
  String get admNotificationsNotSent =>
      'Sending messages is not switched on yet; these settings and texts are saved for when it is.';

  @override
  String get admNotificationsSubtitle =>
      'When the shop may send messages, and the text of each one.';

  @override
  String get admPage => 'Page';

  @override
  String get admPageText => 'Page text';

  @override
  String get admPageTextHelp =>
      'Leave an empty line between paragraphs. A line starting with \"## \" becomes a heading; on the FAQ page, each heading is a question.';

  @override
  String get admPagesSubtitle =>
      'About, Contact, Privacy, Terms, Affiliate disclosure and FAQ. A published page replaces the built-in text.';

  @override
  String get admPickPage => 'Choose which page this is.';

  @override
  String get admPublishedOnSite => 'Show this text in the shop';

  @override
  String get admPublishedOnSiteHelp =>
      'Off: the shop keeps showing its built-in text.';

  @override
  String get admPushOn => 'Push notifications on';

  @override
  String get admScheduled => 'Scheduled';

  @override
  String get admSectionBanners => 'Banners';

  @override
  String get admSectionCoupons => 'Coupons and deals';

  @override
  String get admSectionFeatured => 'Featured';

  @override
  String get admSectionForYou => 'Picked for you';

  @override
  String get admSectionOrder => 'Sections and their order';

  @override
  String get admSectionTrending => 'Trending';

  @override
  String get admSendingRules => 'Sending rules';

  @override
  String get admSeoSubtitle =>
      'How the shop appears in search results and when a link is shared.';

  @override
  String get admShareImage => 'Share picture';

  @override
  String get admShareImageHelp =>
      'Shown when a link to the shop is shared. Best size: 1200 × 630.';

  @override
  String get admSiteAddress => 'Shop address';

  @override
  String get admSiteDescription => 'Description in search results';

  @override
  String get admSiteTitle => 'Title in search results';

  @override
  String get admSitemap => 'Sitemap';

  @override
  String get admSitemapHelp =>
      'A list of all shop pages for search engines. Download it and put it in the web folder, or submit it in Google Search Console.';

  @override
  String get admSource => 'Source';

  @override
  String get admStarts => 'Starts';

  @override
  String get admSubscribed => 'Subscribed';

  @override
  String get admSubscribers => 'Subscribers';

  @override
  String get admTemplatePlaceholders =>
      'You can use these in messages; they are filled in when sending:';

  @override
  String get admUnsubscribe => 'Unsubscribe';

  @override
  String get admUnsubscribed => 'Unsubscribed';

  @override
  String get admApiKeys => 'Store API keys';

  @override
  String get admApiKeysAfter =>
      'After setting or changing a key, deploy the functions again so they use it:';

  @override
  String get admApiKeysHelp =>
      'For safety, API keys are never shown or saved in this panel. They are kept in Firebase\'s secret storage and only the price-update functions can read them. To set one, run the command below in a terminal in the project folder, then paste the key when it asks.';

  @override
  String get admAverageOrder => 'Average order (₺)';

  @override
  String get admClicksPerDay => 'Clicks to the stores per day';

  @override
  String get admClicksToStores => 'Clicks to stores';

  @override
  String get admCommission => 'Commission';

  @override
  String get admCommissionRate => 'Commission rate (0.05 = 5%)';

  @override
  String get admConnected => 'Connected';

  @override
  String get admConversionRate => 'Share of clicks that buy (0.02 = 2%)';

  @override
  String get admCopied => 'Copied';

  @override
  String get admDuration => 'Duration';

  @override
  String get admEarningsPerClick => 'Earnings per click';

  @override
  String get admEarningsSubtitle =>
      'What the store links earn. The estimate comes from clicks; the reported numbers come from the stores\' partner reports you import.';

  @override
  String get admEdit => 'Edit';

  @override
  String get admErrors => 'Errors';

  @override
  String get admEstimateNumbers => 'Numbers for the estimate';

  @override
  String get admEstimateNumbersHelp =>
      'Used only to estimate earnings from clicks. Adjust them when real reports come in.';

  @override
  String admEstimateSummary(
    String conversion,
    String order,
    String commission,
  ) {
    return '$conversion of clicks buy · average order $order · commission $commission';
  }

  @override
  String get admEstimatedByStore => 'Estimated earnings by store';

  @override
  String get admEstimatedNote => 'Estimate from clicks';

  @override
  String get admFailed => 'Failed';

  @override
  String get admImportFormatHelp =>
      'Import a CSV from the store\'s partner panel with the columns date, store, orders, sales and commission (Turkish column names also work). Importing the same day and store again replaces it.';

  @override
  String get admImportNothing =>
      'No usable rows found. Check that the file has date, store and commission columns.';

  @override
  String get admImportReport => 'Import report';

  @override
  String get admImportRowsMessage =>
      'Each row is saved as that store\'s earnings for that day.';

  @override
  String admImportRowsTitle(int count) {
    return 'Import $count rows?';
  }

  @override
  String admImportSkipped(int count) {
    return '$count rows will be skipped because the date, store or commission is missing.';
  }

  @override
  String admImported(int count) {
    return '$count rows imported';
  }

  @override
  String get admLastSync => 'Last sync';

  @override
  String get admLastSyncFailed => 'Last sync failed';

  @override
  String get admNoReportsHelp =>
      'Import a commission report from the store\'s partner panel to see real earnings here.';

  @override
  String get admNoReportsYet => 'No reports yet';

  @override
  String get admNoSyncs => 'No syncs yet';

  @override
  String get admNoSyncsHelp =>
      'Price updates run on a schedule; each run will be listed here.';

  @override
  String get admNotConnected => 'Not connected';

  @override
  String get admNotConnectedHelp =>
      'Prices from this store aren\'t updated automatically yet. Its connection needs the store\'s API keys (see below) and partner approval.';

  @override
  String get admNotSet => 'Not set';

  @override
  String get admOrders => 'Orders';

  @override
  String admOrdersCount(int count) {
    return '$count orders';
  }

  @override
  String get admReportedEarnings => 'Reported earnings';

  @override
  String get admReportedEntries => 'Imported reports';

  @override
  String get admResult => 'Result';

  @override
  String get admRetry => 'Run again';

  @override
  String get admSales => 'Sales';

  @override
  String admSeconds(String value) {
    return '$value s';
  }

  @override
  String get admStoresSubtitle =>
      'The stores OnePress links to: connection, price updates and tracking.';

  @override
  String get admSucceeded => 'Succeeded';

  @override
  String get admSyncAll => 'Sync all stores';

  @override
  String get admSyncDone => 'Prices updated';

  @override
  String get admSyncNow => 'Sync now';

  @override
  String get admSyncSubtitle =>
      'Every price update, scheduled or started by hand.';

  @override
  String get admTime => 'Time';

  @override
  String get admTrackingCode => 'Tracking code';

  @override
  String get admTrackingCodeHelp =>
      'Added to the end of every link to this store, so purchases are credited to OnePress. Write it exactly as it\'s added, for example &tag=yourname-21. Not a secret. Only owners can change it.';

  @override
  String get admTrigger => 'Started by';

  @override
  String get admTriggerManual => 'By hand';

  @override
  String get admTriggerSchedule => 'Schedule';

  @override
  String get admAccount => 'Account';

  @override
  String get admActive => 'Active';

  @override
  String get admActiveThisWeek => 'Signed in this week';

  @override
  String get admAddNote => 'Add note';

  @override
  String get admAddNoteHint => 'Only the team sees this note.';

  @override
  String get admAdminPanel => 'Admin panel';

  @override
  String get admCantChangeOwnRole =>
      'You can\'t change your own role. Ask another owner.';

  @override
  String get admCountry => 'Country';

  @override
  String get admDeleteAccount => 'Delete account';

  @override
  String get admDeleteAccountMessage =>
      'The account, saved items, outfits and profile are deleted for good. Export the data first if they asked for a copy. This can\'t be undone.';

  @override
  String get admDeleteAccountTitle => 'Delete this account?';

  @override
  String get admDevice => 'Device';

  @override
  String get admDisableAccount => 'Disable account';

  @override
  String get admDisableMessage =>
      'They are signed out everywhere and can\'t sign in until the account is enabled again. Nothing is deleted.';

  @override
  String get admDisableTitle => 'Disable this account?';

  @override
  String get admDisabled => 'Disabled';

  @override
  String get admEmailNotVerified => 'Email not verified';

  @override
  String get admEmailVerified => 'Email verified';

  @override
  String get admEnableAccount => 'Enable account';

  @override
  String get admExportData => 'Export data (KVKK)';

  @override
  String admFailedSignIns(int count) {
    return 'Failed sign-ins ($count today)';
  }

  @override
  String get admFavorites => 'Favourites';

  @override
  String get admInvite => 'Invite';

  @override
  String get admInviteAdmin => 'Invite an admin';

  @override
  String get admInviteHelp =>
      'If the person has no account yet, one is created without a password. You get a link to pass on so they choose their own password; nobody else ever sees it. Owners and managers must set up two-step sign-in.';

  @override
  String admInviteLinkHelp(String email) {
    return 'Send this link to $email yourself (for example by email). It lets them choose a password and works once. They can also use \"Forgot password\" on the sign-in page.';
  }

  @override
  String get admInviteLinkTitle => 'Link to choose a password';

  @override
  String get admInvited => 'Invited';

  @override
  String get admInvitedOn => 'Invited on';

  @override
  String get admJoined => 'Joined';

  @override
  String get admLastSignIn => 'Last sign-in';

  @override
  String get admLoadMore => 'Load more';

  @override
  String get admLoginsSubtitle =>
      'Who signed in, from what kind of device and country. After 5 failed admin sign-ins in 15 minutes the account is locked for 15 minutes.';

  @override
  String get admMfaRule =>
      'Owners and managers must sign in with a code from an authenticator app (two-step sign-in).';

  @override
  String get admNeverSignedIn => 'Not signed in yet';

  @override
  String get admNoFailures => 'No failed sign-ins';

  @override
  String get admNoFailuresHelp => 'Failed admin sign-ins will be listed here.';

  @override
  String get admNoSignIns => 'No sign-ins yet';

  @override
  String get admNoSignInsHelp =>
      'Sign-ins to the shop and to this panel will be listed here.';

  @override
  String get admNoUsers => 'No accounts';

  @override
  String get admNoUsersHelp => 'Accounts created in the shop will appear here.';

  @override
  String get admNotSubscribed => 'Not subscribed';

  @override
  String admPasswordResetMessage(String email) {
    return 'Firebase will email $email a link to choose a new password. You never see or set their password.';
  }

  @override
  String get admPasswordResetSent => 'Password reset email sent';

  @override
  String get admProfile => 'Profile';

  @override
  String get admReason => 'Reason';

  @override
  String get admRecentSignIns => 'Recent sign-ins';

  @override
  String get admRemoveFromTeam => 'Remove from team';

  @override
  String get admRemoveFromTeamMessage =>
      'They lose access to the admin panel right away. Their shop account stays.';

  @override
  String get admRemoveFromTeamTitle => 'Remove from the team?';

  @override
  String get admRemoved => 'Removed';

  @override
  String get admRole => 'Role';

  @override
  String get admRoleEditorHelp =>
      'Products, categories, content, marketing and translations.';

  @override
  String get admRoleManagerHelp =>
      'Everything except the admin team and settings.';

  @override
  String get admRoleOwnerHelp =>
      'Everything, including the admin team, settings and backups.';

  @override
  String get admRoleSupportHelp =>
      'Support messages; can look at users and sign-ins but not change them.';

  @override
  String get admRoleViewerHelp =>
      'Can look at everything allowed, change nothing.';

  @override
  String get admRolesExplained => 'What each role can do';

  @override
  String get admSavedItems => 'Saved items';

  @override
  String get admSavedLooks => 'Saved outfits';

  @override
  String get admSendPasswordReset => 'Send password reset';

  @override
  String get admShop => 'Shop';

  @override
  String get admSignInMethod => 'Signs in with';

  @override
  String get admSignIns => 'Sign-ins';

  @override
  String get admTeamMembers => 'Team members';

  @override
  String get admTeamNotes => 'Team notes';

  @override
  String get admTeamNotesHelp =>
      'Private notes about this shopper, for example from a support conversation. The shopper never sees them.';

  @override
  String get admTeamSubtitle =>
      'People who can open this panel and what they may do.';

  @override
  String get admUnlock => 'Unlock';

  @override
  String get admUnlockAccount => 'Unlock an account';

  @override
  String get admUnlockHelp =>
      'Type the email of the locked account. Locks also end by themselves after 15 minutes.';

  @override
  String get admUnlocked => 'Unlocked';

  @override
  String get admUserId => 'User ID';

  @override
  String get admUsersSubtitle =>
      'Shop accounts. Open one to see details, disable it, reset the password or export its data.';

  @override
  String get admUsersTotal => 'Accounts';

  @override
  String get admWhere => 'Where';

  @override
  String get admYou => 'you';

  @override
  String get admNewInSevenDays => 'New in 7 days';

  @override
  String get admAll => 'All';

  @override
  String get admAssignedTo => 'Assigned to';

  @override
  String get admAssignedToMe => 'Assigned to me';

  @override
  String get admHistory => 'History';

  @override
  String get admHistoryAssigned => 'assigned';

  @override
  String get admHistoryReplied => 'opened a reply';

  @override
  String admHistoryStatus(String status) {
    return 'status: $status';
  }

  @override
  String get admMarkDone => 'Mark as done';

  @override
  String get admNoMessages => 'No messages';

  @override
  String get admNoMessagesHelp =>
      'Messages sent with the shop\'s contact form appear here.';

  @override
  String get admNoSubject => '(no subject)';

  @override
  String get admNotDone => 'Not done';

  @override
  String get admPickMessage => 'Choose a message';

  @override
  String get admPickMessageHelp =>
      'Pick a message on the left to read and answer it.';

  @override
  String get admReplyByEmail => 'Reply by email';

  @override
  String get admReplyHelp =>
      'Opens your email app with the address filled in. Your reply is sent from your own mailbox.';

  @override
  String get admSearchMessages => 'Search messages';

  @override
  String get admSignedInShopper => 'signed-in shopper';

  @override
  String get admStatusDone => 'Done';

  @override
  String get admStatusNew => 'New';

  @override
  String get admStatusOpen => 'In progress';

  @override
  String get admSupportSubtitle =>
      'Messages from the contact form. The shop has no reviews, so there\'s nothing to moderate.';

  @override
  String admBuiltInText(String text) {
    return 'Built-in: $text';
  }

  @override
  String get admChanged => 'Changed';

  @override
  String get admChangedTexts => 'Changed texts';

  @override
  String get admImportNoChanges =>
      'The file has no changes compared with the current texts.';

  @override
  String get admImportTextsMessage =>
      'The changed texts go live in the shop right away.';

  @override
  String admImportTextsTitle(int count) {
    return 'Change $count texts?';
  }

  @override
  String admKeepPlaceholders(String list) {
    return 'Keep these words exactly, with their brackets; they are filled in by the shop: $list';
  }

  @override
  String get admKey => 'Text key';

  @override
  String get admMissingLabel => 'Missing';

  @override
  String get admMissingTexts => 'Missing translations';

  @override
  String admPlaceholderMissing(String langs) {
    return 'Not saved: a placeholder is missing in $langs.';
  }

  @override
  String get admResetToBuiltIn => 'Reset to built-in';

  @override
  String get admShow => 'Show';

  @override
  String get admTextReadOnly =>
      'This text changes with a number (plural forms), so it can only be changed in the app\'s code.';

  @override
  String get admTexts => 'Texts';

  @override
  String get admTranslationsCsvHelp =>
      'Export CSV gives one row per text with the columns key, en, tr, ar, fr, so. Edit it (for example in a spreadsheet), then use Import CSV; only changed cells are saved.';

  @override
  String get admTranslationsSubtitle =>
      'Every text in the shop in five languages. Saved changes appear in the shop right away, without a new release.';

  @override
  String get admAfter => 'After';

  @override
  String get admArea => 'Area';

  @override
  String get admAuditSubtitle =>
      'Every change made in this panel: who, what, before and after, when and from which country. Nobody can edit or delete these entries.';

  @override
  String get admBackupBucket => 'Backup storage bucket';

  @override
  String get admBackupBucketHelp =>
      'A Cloud Storage bucket in the same project. Leave empty to use the default name shown.';

  @override
  String get admBackupNow => 'Back up now';

  @override
  String get admBackupStarted => 'Backup started. It takes a few minutes.';

  @override
  String get admBackups => 'Backups';

  @override
  String admBackupsUnavailable(String bucket) {
    return 'The backup bucket $bucket can\'t be read yet. Create it first (see the Admin guide).';
  }

  @override
  String get admBefore => 'Before';

  @override
  String get admChange => 'Change';

  @override
  String admChangedFields(String fields) {
    return 'Changed: $fields';
  }

  @override
  String get admCheck => 'Check';

  @override
  String get admConsoleFirestore => 'Database usage';

  @override
  String get admConsoleFunctions => 'Function logs';

  @override
  String get admConsoleUsage => 'Usage and billing';

  @override
  String get admContactEmail => 'Contact email';

  @override
  String get admCookieBannerOn => 'Show the cookie notice';

  @override
  String get admCookieBannerText => 'Cookie notice text';

  @override
  String get admCookiesKvkk => 'Cookies and KVKK';

  @override
  String get admCreated => 'Created';

  @override
  String get admCurrencyNote =>
      'Prices are shown in Turkish lira (₺, TRY), formatted for each visitor\'s language.';

  @override
  String get admDailyBackups => 'Daily backups';

  @override
  String get admDailyBackupsHelp =>
      'Every night the whole database is copied to the backup bucket.';

  @override
  String get admDeletedKind => 'Deleted';

  @override
  String get admEmailAndBackups => 'Weekly email and backups';

  @override
  String get admFavicon => 'Browser tab icon';

  @override
  String get admGeneral => 'General';

  @override
  String get admHealthBackup => 'Newest backup';

  @override
  String get admHealthMissing => 'none yet';

  @override
  String get admHealthStats => 'Daily statistics (yesterday)';

  @override
  String get admHealthSync => 'Latest price update';

  @override
  String get admInstagram => 'Instagram link';

  @override
  String get admItem => 'Item';

  @override
  String get admKvkkHelp =>
      'Shown on the Privacy page and next to sign-up and newsletter forms. Have a lawyer check it.';

  @override
  String get admKvkkText => 'KVKK notice (aydınlatma metni)';

  @override
  String get admMaintenance => 'Maintenance mode';

  @override
  String get admMaintenanceHelp =>
      'Visitors see only the message below. The admin panel keeps working.';

  @override
  String get admMaintenanceMessage => 'Message during maintenance';

  @override
  String get admMaintenanceOn => 'Shop under maintenance';

  @override
  String get admNoAudit => 'No changes yet';

  @override
  String get admNoAuditHelp =>
      'Changes made in the admin panel will be listed here.';

  @override
  String get admNoBackups => 'No backups yet.';

  @override
  String get admRestoreHelp =>
      'Restoring overwrites the current data with the backup, so do it only when needed. In a terminal with the Google Cloud CLI, run the command below with the backup\'s address from the list.';

  @override
  String get admRestoreTitle => 'How to restore a backup';

  @override
  String get admSettingsSubtitle =>
      'Shop-wide settings. Only owners can change them.';

  @override
  String get admSiteName => 'Shop name';

  @override
  String get admSystem => 'System';

  @override
  String get admSystemHealth => 'System health';

  @override
  String get admTagline => 'Short description';

  @override
  String get admWeeklyEmail => 'Weekly summary email';

  @override
  String get admWeeklyEmailHelp =>
      'Every Monday: visitors, clicks, estimated earnings and new sign-ups. Needs the Trigger Email extension.';

  @override
  String get admWeeklyEmailTo => 'Send it to';

  @override
  String get admWho => 'Who';

  @override
  String get admCatalogSnapshot => 'Catalogue on the last day';

  @override
  String get admClickCountries => 'Clicks by country';

  @override
  String get admClicksAndEarnings => 'Clicks and estimated earnings per day';

  @override
  String get admClicksByCategory => 'Clicks by category';

  @override
  String get admClicksByStore => 'Clicks by store';

  @override
  String get admCountries => 'Countries';

  @override
  String get admDevices => 'Devices';

  @override
  String get admMeasure => 'Measure';

  @override
  String get admMostClickedProducts => 'Most clicked products';

  @override
  String get admNoResultSearches => 'Searches with no results';

  @override
  String get admProductsPerStore => 'Products per store';

  @override
  String get admReportClicks => 'Clicks and earnings';

  @override
  String get admReportTraffic => 'Traffic';

  @override
  String get admReportsNote =>
      'Reports use the daily totals, calculated every night (Istanbul time) and when you press Refresh on the dashboard. Guests are counted without personal data.';

  @override
  String get admReportsSubtitle =>
      'Choose a report and a period, then export it as CSV or PDF.';

  @override
  String get admSearchTerm => 'Search';

  @override
  String get admSearchesPerDay => 'Searches per day';

  @override
  String get admSignupsPerDay => 'Sign-ups per day';

  @override
  String get admVisitorsPerDay => 'Visitors per day';

  @override
  String get admSkipSignIn => 'Skip sign-in';

  @override
  String get admSkipSignInNote =>
      'Preview on this computer only, with sample data. The live website always asks you to sign in.';

  @override
  String get admImportProducts => 'Import products';

  @override
  String get admImportProductsDone => 'New AliExpress products added';

  @override
  String get admImportProductsHelp =>
      'Adds AliExpress best sellers for Kenya, Djibouti, Somalia and Ethiopia, priced in US dollars, and refreshes prices. Runs by itself every night on GitHub; this button opens it there, where “Run workflow” starts it now. Products already in the shop keep your edits.';

  @override
  String get admLoginResetNeedEmail =>
      'Type your email above first, then press “Forgot password?”.';

  @override
  String admLoginResetSent(String email) {
    return 'If $email has an admin account, we’ve emailed it a link to choose a password. Check the inbox and the spam folder.';
  }

  @override
  String get admLoginCreate => 'Create an admin account';

  @override
  String get admLoginCreateIntro =>
      'Choose the email and password you will sign in with. An owner must give the account access before it can enter the admin.';

  @override
  String get admLoginConfirmPassword => 'Repeat password';

  @override
  String get admLoginCreateButton => 'Create account';

  @override
  String get admLoginBackToSignIn => 'Back to sign in';

  @override
  String get admLoginPasswordShort =>
      'Use at least 8 characters for the password.';

  @override
  String get admLoginPasswordMismatch => 'The two passwords are not the same.';

  @override
  String get admLoginEmailInUse =>
      'This email already has an account. Go back to sign in and press “Forgot password?” to choose a password for it.';

  @override
  String get admLoginEmailInvalid => 'Enter a valid email address.';

  @override
  String get admLoginNotAdminHint =>
      'An owner has to give this account access. After that, sign out and sign in again.';

  @override
  String get navHome => 'Home';

  @override
  String get navSearch => 'Search';

  @override
  String get navOutfit => 'Outfit';

  @override
  String get navSaved => 'Saved';

  @override
  String get navAccount => 'Account';

  @override
  String get navOutfitBuilder => 'Outfit Builder';

  @override
  String get navMainNavigation => 'Main navigation';

  @override
  String get navAll => 'All';

  @override
  String navSubcategorySemantic(String section, String subcategory) {
    return '$section: $subcategory';
  }

  @override
  String get navHomeLink => 'OnePress home';

  @override
  String get navCompare => 'Compare';

  @override
  String get navAbout => 'About';

  @override
  String get navContact => 'Contact';

  @override
  String get navAffiliateDisclosure => 'Affiliate disclosure';

  @override
  String get navPrivacyPolicy => 'Privacy Policy';

  @override
  String get navTermsOfUse => 'Terms of Use';

  @override
  String get navFooterTagline =>
      'Shopping in one press. Search Amazon.com.tr, Trendyol and Shein at once, dress the model and buy the whole look.';

  @override
  String get navFooterShop => 'Shop';

  @override
  String get navFooterTools => 'Tools';

  @override
  String get navFooterStores => 'Stores';

  @override
  String get navFooterCompany => 'Company';

  @override
  String navFooterCommission(String amazonDisclosure) {
    return 'OnePress may earn a commission when you buy through links on this site. $amazonDisclosure';
  }

  @override
  String get titleHome =>
      'OnePress | Compare Amazon.com.tr, Trendyol and Shein';

  @override
  String get titleProduct => 'Product';

  @override
  String titleQuery(String query) {
    return '“$query”';
  }

  @override
  String titleSubcategoryInCategory(String subcategory, String category) {
    return '$subcategory · $category';
  }

  @override
  String titleShopCategory(String category) {
    return 'Shop $category';
  }

  @override
  String get titleLogIn => 'Log in';

  @override
  String get titleComparePrices => 'Compare prices';

  @override
  String get titleDesignSystem => 'Design system';

  @override
  String get titleNotFound => 'Page not found';

  @override
  String get homePriceDrops => 'Price drops';

  @override
  String homePriceDropsNew(int count) {
    return 'Price drops, $count new';
  }

  @override
  String get homeTrendingTitle => 'Trending now';

  @override
  String get homeTrendingSubtitle => 'What people are buying this week';

  @override
  String homeTrendingInCategory(String category) {
    return 'Trending in $category';
  }

  @override
  String get homeSeeAll => 'See all';

  @override
  String homeNothingTrending(String category) {
    return 'Nothing trending in $category yet.';
  }

  @override
  String get homeNothingTrendingYet => 'Nothing trending yet.';

  @override
  String get homeForYouTitle => 'For you';

  @override
  String get homeForYouSubtitle => 'Picked from all three stores';

  @override
  String homeMoreInCategory(String category) {
    return 'More in $category';
  }

  @override
  String homeLookPieces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pieces',
      one: '$count piece',
    );
    return '$_temp0';
  }

  @override
  String homeLookStores(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stores',
      one: '$count store',
    );
    return '$_temp0';
  }

  @override
  String get homeHeroEyebrow => 'The Outfit Builder';

  @override
  String get homeHeroTitle => 'Your whole look, one press away.';

  @override
  String get homeHeroBody =>
      'Search Amazon.com.tr, Trendyol and Shein at once. Tap clothes to dress the model, then buy every piece from the store that has it cheapest.';

  @override
  String get homeDressTheModel => 'Dress the model';

  @override
  String get homeBrowseTrending => 'Browse trending';

  @override
  String get homePricesFrom => 'Prices from';

  @override
  String get homeBuyTheLook => 'Buy the look';

  @override
  String homeBuyTheLookSemantic(String summary, String price) {
    return 'Buy the look, $summary, $price';
  }

  @override
  String get homeOnTheModel => 'On the model';

  @override
  String get homeTotal => 'Total';

  @override
  String get homeMobileHeroTitle => 'Dress the model. Buy the whole look.';

  @override
  String get homeTryIt => 'Try it';

  @override
  String homeCollectionSemantic(String title, String subtitle) {
    return '$title collection. $subtitle';
  }

  @override
  String get homeShopTheEdit => 'Shop the edit';

  @override
  String get homeNoPriceDrops => 'No price drops right now.';

  @override
  String homePriceDropSemantic(String product, String price, String oldPrice) {
    return '$product, now $price, was $oldPrice';
  }

  @override
  String searchAllOf(String name) {
    return 'All $name';
  }

  @override
  String searchBestSellersIn(String place) {
    return 'Best sellers in $place';
  }

  @override
  String get searchBestSellersSubtitle =>
      'What shoppers buy most across all three stores';

  @override
  String searchPlaceSubcategory(String category, String subcategory) {
    return '$category $subcategory';
  }

  @override
  String searchTitleQuery(String query) {
    return '“$query”';
  }

  @override
  String searchTitleQueryIn(String query, String place) {
    return '“$query” in $place';
  }

  @override
  String get searchTitleAll => 'Search all three stores';

  @override
  String get searchSearching => 'Searching Amazon.com.tr, Trendyol and Shein…';

  @override
  String searchSummaryBrowse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products',
      one: '$count product',
    );
    return '$_temp0 from Amazon.com.tr, Trendyol and Shein, trending first.';
  }

  @override
  String searchSummaryBrowseIn(int count, String place) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products',
      one: '$count product',
    );
    return '$_temp0 in $place from Amazon.com.tr, Trendyol and Shein, trending first.';
  }

  @override
  String searchSummaryResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results',
      one: '$count result',
    );
    return '$_temp0 across Amazon.com.tr, Trendyol and Shein.';
  }

  @override
  String searchSummaryResultsIn(int count, String place) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results',
      one: '$count result',
    );
    return '$_temp0 in $place across Amazon.com.tr, Trendyol and Shein.';
  }

  @override
  String get searchEyebrowShop => 'Shop';

  @override
  String get searchRecent => 'Recent searches';

  @override
  String get searchClear => 'Clear';

  @override
  String get searchClearRecent => 'Clear recent searches';

  @override
  String searchAgain(String query) {
    return 'Search $query again';
  }

  @override
  String get searchPopular => 'Popular searches';

  @override
  String searchCategoryChip(String name) {
    return 'Category $name';
  }

  @override
  String searchSubcategoryChip(String name) {
    return 'Subcategory $name';
  }

  @override
  String searchStoreChip(String name) {
    return 'Store $name';
  }

  @override
  String get searchOnSale => 'On sale';

  @override
  String get searchFilters => 'Filters';

  @override
  String searchFiltersCount(int count) {
    return 'Filters ($count)';
  }

  @override
  String get searchClearAll => 'Clear all';

  @override
  String get searchNoMatchTitle => 'Nothing matches those filters';

  @override
  String searchNoResultsTitle(String query) {
    return 'No results for “$query”';
  }

  @override
  String get searchNoMatchMessage =>
      'Try removing a filter to see more from all three stores.';

  @override
  String get searchNoResultsMessage =>
      'Check the spelling, or try a broader word like “shirt” or “bag”.';

  @override
  String get searchClearFilters => 'Clear filters';

  @override
  String get searchBrowseEverything => 'Browse everything';

  @override
  String get searchSortBy => 'Sort by';

  @override
  String get searchFilterCategory => 'Category';

  @override
  String get searchFilterDeals => 'Deals';

  @override
  String get searchFilterOnSale => 'On sale or price dropped';

  @override
  String searchOptionResults(String label, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results',
      one: '$count result',
    );
    return '$label, $_temp0';
  }

  @override
  String get searchNoResultsButton => 'No results';

  @override
  String searchShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results',
      one: '$count result',
    );
    return 'Show $_temp0';
  }

  @override
  String get searchSort => 'Sort';

  @override
  String searchSortValue(String sort) {
    return 'Sort: $sort';
  }

  @override
  String searchSortBySemantic(String sort) {
    return 'Sort by, $sort';
  }

  @override
  String get searchTermJeans => 'Jeans';

  @override
  String get searchTermDresses => 'Dresses';

  @override
  String get searchTermSneakers => 'Sneakers';

  @override
  String get searchTermOvershirt => 'Overshirt';

  @override
  String get searchTermEarbuds => 'Earbuds';

  @override
  String get searchTermAirFryer => 'Air fryer';

  @override
  String get searchLoadErrorTitle => 'Couldn’t load products';

  @override
  String get searchLoadErrorMessage => 'Check your connection and try again.';

  @override
  String get searchShowMore => 'Show more';

  @override
  String get searchLoadMoreError => 'Couldn’t load more products.';

  @override
  String searchShowingOf(int shown, int total) {
    return 'Showing $shown of $total';
  }

  @override
  String get searchFilterGender => 'Gender';

  @override
  String infoLastUpdated(String date) {
    return 'Last updated $date';
  }

  @override
  String get infoBack => 'Back';

  @override
  String get infoAboutEyebrow => 'About';

  @override
  String get infoAboutTitle => 'Shopping in one press';

  @override
  String get infoAboutIntro =>
      'OnePress puts Amazon.com.tr, Trendyol and Shein in one search, so you can compare prices in Turkish lira and build a whole outfit without opening three apps.';

  @override
  String get infoAboutWhatHeading => 'What we do';

  @override
  String get infoAboutWhatBody =>
      'Search once and see matching products from all three stores side by side. Dress the model in the Outfit Builder to see how pieces go together, then buy each one from the store that sells it.';

  @override
  String get infoAboutNotHeading => 'What we don’t do';

  @override
  String get infoAboutNotBody =>
      'OnePress is not a shop. We don’t take payments, hold stock or ship orders. When you buy, you check out on the store’s own site, and that store handles payment, delivery and returns.';

  @override
  String get infoAboutPaidHeading => 'How we’re paid';

  @override
  String get infoAboutPaidBody =>
      'Some links to stores are affiliate links. If you buy after following one, the store may pay us a small commission. It never changes the price you pay, and it never decides which store we show first.';

  @override
  String get infoAboutTurkeyHeading => 'Based in Turkey';

  @override
  String get infoAboutTurkeyBody =>
      'OnePress is based in Turkey and searches each store’s site for Turkey. Prices are shown in Turkish lira (₺).';

  @override
  String get infoAboutFounderHeading => 'One founder, one press';

  @override
  String get infoAboutFounderBody1 =>
      'OnePress is the work of Saad, our founder and CEO: a young entrepreneur with a computer engineering degree and a simple idea. Shopping should take one press, not ten tabs.';

  @override
  String get infoAboutFounderBody2 =>
      'He doesn’t just run the company, he codes it. As a full-stack developer, Saad builds both sides of OnePress: the backend that keeps every product and price fresh behind the scenes, and the frontend you’re pressing right now.';

  @override
  String get infoContactEyebrow => 'Contact';

  @override
  String get infoContactTitle => 'Get in touch';

  @override
  String get infoContactIntro =>
      'Questions, feedback or a partnership idea? Email us and a person will reply within two working days.';

  @override
  String get infoContactOrderHeading => 'About an order';

  @override
  String get infoContactOrderBody =>
      'Orders are placed with the store, not with OnePress, so the store can help fastest with payment, delivery, sizes and returns. Look for the help or contact link on the store’s site.';

  @override
  String get infoContactDataHeading => 'Your data';

  @override
  String get infoContactDataBody =>
      'To ask what we hold about you or to have it deleted, email us from the address on your OnePress account.';

  @override
  String get infoContactEmailUs => 'Email us';

  @override
  String get infoContactCopyAddress => 'Copy address';

  @override
  String get infoContactCopied => 'Email address copied';

  @override
  String get infoPrivacyEyebrow => 'Privacy Policy';

  @override
  String get infoPrivacyTitle => 'Your privacy';

  @override
  String get infoPrivacyIntro =>
      'This policy explains what OnePress keeps about you, where it is kept and what happens when you follow a link to a store.';

  @override
  String get infoPrivacyKeepHeading => 'What we keep';

  @override
  String get infoPrivacyKeepBody =>
      'To remember your choices between visits, OnePress stores:';

  @override
  String get infoPrivacyKeepAccount =>
      'Your name and email, if you create an account.';

  @override
  String get infoPrivacyKeepItems =>
      'Items you save, looks you build and your recent searches.';

  @override
  String get infoPrivacyKeepSettings =>
      'Settings such as dark mode, sizes, preferred stores and price-drop alerts.';

  @override
  String get infoPrivacyWhereHeading => 'Where it is kept';

  @override
  String get infoPrivacyWhereBody =>
      'This information is saved in your browser or on your device. Clearing your browser or app data removes all of it; logging out removes your sign-in. We do not sell it, and we do not share it with advertisers.';

  @override
  String get infoPrivacyLinksHeading => 'Links to stores';

  @override
  String get infoPrivacyLinksBody =>
      'When you open a product on Amazon.com.tr, Trendyol or Shein, you leave OnePress. The store may set its own cookies, including an affiliate cookie that tells it OnePress sent you. What happens next is covered by that store’s privacy policy.';

  @override
  String get infoPrivacyChoicesHeading => 'Your choices';

  @override
  String infoPrivacyChoicesBody(String email) {
    return 'You can use OnePress as a guest without an account. You can ask us what we hold about you, or ask us to delete it, by emailing $email.';
  }

  @override
  String get infoPrivacyChangesHeading => 'Changes';

  @override
  String get infoPrivacyChangesBody =>
      'If this policy changes, we will update the date at the top of this page.';

  @override
  String get infoTermsEyebrow => 'Terms of Use';

  @override
  String get infoTermsTitle => 'Terms of use';

  @override
  String get infoTermsIntro =>
      'By using OnePress you agree to these terms. Please read them together with our Privacy Policy.';

  @override
  String get infoTermsServiceHeading => 'Our service';

  @override
  String get infoTermsServiceBody =>
      'OnePress helps you find and compare products sold by Amazon.com.tr, Trendyol and Shein. We are not the seller of any product and are not a party to your purchase.';

  @override
  String get infoTermsPricesHeading => 'Prices and stock';

  @override
  String get infoTermsPricesBody =>
      'We show prices and availability as we last saw them. Stores change them often, so the price and stock on the store’s site at checkout are the ones that apply.';

  @override
  String get infoTermsBuyingHeading => 'Buying from a store';

  @override
  String get infoTermsBuyingBody =>
      'Payment, delivery, returns, refunds and warranties are handled by the store you buy from, under that store’s own terms.';

  @override
  String get infoTermsAccountHeading => 'Your account';

  @override
  String get infoTermsAccountBody =>
      'Keep your login details private. You are responsible for activity on your account. You can stop using OnePress at any time.';

  @override
  String get infoTermsFairUseHeading => 'Fair use';

  @override
  String get infoTermsFairUseBody =>
      'Don’t misuse OnePress, for example by copying the catalogue in bulk, interfering with the site or using it for anything unlawful.';

  @override
  String get infoTermsLiabilityHeading => 'Liability';

  @override
  String get infoTermsLiabilityBody =>
      'OnePress is provided as it is. We work to keep it accurate and available but cannot promise it will always be. We are not responsible for products, orders or services provided by stores.';

  @override
  String get infoTermsContactHeading => 'Contact';

  @override
  String infoTermsContactBody(String email) {
    return 'Questions about these terms: $email.';
  }

  @override
  String get infoAffiliateEyebrow => 'Affiliate disclosure';

  @override
  String get infoAffiliateTitle => 'How OnePress is paid';

  @override
  String get infoAffiliateIntro =>
      'OnePress is free to use. We are paid through affiliate links, and we want you to know exactly how that works.';

  @override
  String get infoAffiliateLinksHeading => 'Affiliate links';

  @override
  String get infoAffiliateLinksBody =>
      'Many “Buy on …” buttons and store links on OnePress are affiliate links. If you follow one and buy something, the store may pay us a commission. You pay the same price either way.';

  @override
  String get infoAffiliateAmazonHeading => 'Amazon Associates';

  @override
  String get infoAffiliateAmazonBody =>
      'As an Amazon Associate, we earn from qualifying purchases.';

  @override
  String get infoAffiliateOtherHeading => 'Other stores';

  @override
  String get infoAffiliateOtherBody =>
      'OnePress may also take part in affiliate programmes run by Trendyol and Shein, or by networks that work with them.';

  @override
  String get infoAffiliateFairHeading => 'Our results stay fair';

  @override
  String get infoAffiliateFairBody =>
      'Commissions never change which products we show or the order of prices. The cheapest offer is marked as the best price, whichever store it comes from.';

  @override
  String get outfitPieceUnavailable =>
      'That piece isn\'t available to try on any more.';

  @override
  String get outfitLookCleared => 'Look cleared';

  @override
  String get outfitUndo => 'Undo';

  @override
  String outfitLookSaved(String name) {
    return '$name saved';
  }

  @override
  String outfitLookAlreadySaved(String name) {
    return '$name is already saved';
  }

  @override
  String get outfitView => 'View';

  @override
  String outfitLookName(int number) {
    return 'Look $number';
  }

  @override
  String get outfitLoadErrorTitle => 'Couldn\'t load the wardrobe';

  @override
  String get outfitLoadErrorMessage => 'Check your connection and try again.';

  @override
  String get outfitTryAgain => 'Try again';

  @override
  String get outfitDressTheModel => 'Dress the model.';

  @override
  String get outfitShuffle => 'Shuffle a look';

  @override
  String get outfitClear => 'Clear the look';

  @override
  String get outfitBuilderTitle => 'Outfit Builder';

  @override
  String get outfitIntro =>
      'Tap a top, bottom and shoes to try them on. Every piece is priced at the store that sells it cheapest, so the whole look costs as little as it can.';

  @override
  String get outfitOnTheModel => 'On the model';

  @override
  String get outfitNothingOnYet => 'Nothing on yet';

  @override
  String get outfitWholeLook => 'Whole look';

  @override
  String get outfitBuyTheLook => 'Buy the look';

  @override
  String get outfitTapAPiece => 'Tap a piece below';

  @override
  String get outfitNoneOn => 'None on';

  @override
  String outfitWearing(String title) {
    return 'Wearing $title';
  }

  @override
  String get outfitAddTop => 'Add a top or dress';

  @override
  String get outfitAddBottom => 'Add a bottom';

  @override
  String get outfitAddShoes => 'Add shoes';

  @override
  String get outfitListSeparator => ', ';

  @override
  String outfitListAnd(String items, String last) {
    return '$items and $last';
  }

  @override
  String outfitPieceTileOn(String title, String price, String store) {
    return '$title, $price on $store, on the model, tap to take off';
  }

  @override
  String outfitPieceTileOff(String title, String price, String store) {
    return '$title, $price on $store, tap to try on';
  }

  @override
  String get outfitSale => 'Sale';

  @override
  String get outfitYourLook => 'Your look';

  @override
  String get outfitNothingOnModel => 'Nothing on the model yet.';

  @override
  String outfitSaves(String amount) {
    return 'Saves $amount';
  }

  @override
  String outfitEachPieceFrom(String stores) {
    return 'Each piece from its cheapest store: $stores.';
  }

  @override
  String get outfitSaved => 'Saved';

  @override
  String get outfitSaveLook => 'Save look';

  @override
  String outfitPieceRowSemantics(String title, String price, String store) {
    return '$title, $price on $store. Open details';
  }

  @override
  String outfitTakeOff(String title) {
    return 'Take off $title';
  }

  @override
  String outfitPieceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pieces',
      one: '$count piece',
    );
    return '$_temp0';
  }

  @override
  String outfitStoreCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stores',
      one: '$count store',
    );
    return '$_temp0';
  }

  @override
  String get outfitBuySheetIntro =>
      'Each piece opens on the store that sells it cheapest. You check out on their site.';

  @override
  String outfitBuyPieceSemantics(String title, String store) {
    return 'Buy $title on $store, opens in a new tab';
  }

  @override
  String get outfitPhotoDress => 'Dress';

  @override
  String get outfitPhotoTop => 'Top';

  @override
  String get outfitPhotoBottom => 'Bottom';

  @override
  String get outfitPhotoShoes => 'Shoes';

  @override
  String get outfitNoTopYet => 'No top yet';

  @override
  String get outfitNoBottomYet => 'No bottom yet';

  @override
  String get outfitNoShoesYet => 'No shoes yet';

  @override
  String outfitPhotoSemantics(String label, String name) {
    return '$label: $name, photo. Opens the product';
  }

  @override
  String get outfitBaseLayers => 'base layers';

  @override
  String get modelLabel => 'Model';

  @override
  String get modelSkinTone => 'Skin tone';

  @override
  String modelSkinToneOption(String tone) {
    return '$tone skin tone';
  }

  @override
  String get modelHaircut => 'Haircut';

  @override
  String get modelHairColour => 'Hair colour';

  @override
  String modelHairOption(String colour) {
    return '$colour hair';
  }

  @override
  String get modelHijabColour => 'Hijab colour';

  @override
  String modelHijabOption(String colour) {
    return '$colour hijab';
  }

  @override
  String get modelHijab => 'Hijab';

  @override
  String get modelSunglasses => 'Sunglasses';

  @override
  String get modelJewellery => 'Jewellery';

  @override
  String modelDescribeHair(
    String figure,
    String tone,
    String colour,
    String cut,
    String outfit,
  ) {
    return '$figure model with $tone skin tone and $colour $cut hair, wearing $outfit';
  }

  @override
  String modelDescribeHijab(
    String figure,
    String tone,
    String colour,
    String outfit,
  ) {
    return '$figure model with $tone skin tone and a $colour hijab, wearing $outfit';
  }

  @override
  String modelWithSunglasses(String description) {
    return '$description, sunglasses';
  }

  @override
  String modelWithJewellery(String description) {
    return '$description, jewellery';
  }

  @override
  String get outfitAddJacket => 'Add a jacket';

  @override
  String get outfitAddAccessory => 'Add a bag or watch';

  @override
  String get outfitPhotoJacket => 'Jacket';

  @override
  String get outfitPhotoAccessory => 'Accessory';

  @override
  String get outfitNoJacketYet => 'No jacket yet';

  @override
  String get outfitNoAccessoryYet => 'No accessory yet';

  @override
  String get outfitPreviewComingSoon => 'Preview coming soon';

  @override
  String get modelBody => 'Body';

  @override
  String get modelHeight => 'Height';

  @override
  String get modelWeight => 'Weight';

  @override
  String modelHeightValue(int cm) {
    return '$cm cm';
  }

  @override
  String modelWeightValue(int kg) {
    return '$kg kg';
  }

  @override
  String get modelBodyReset => 'Reset';

  @override
  String get outfitNoPieces =>
      'No pieces here yet. They\'ll show up as soon as products are added to the shop.';

  @override
  String get commonBack => 'Back';

  @override
  String get commonSave => 'Save';

  @override
  String get commonView => 'View';

  @override
  String get commonCompare => 'Compare';

  @override
  String get commonTryOn => 'Try on';

  @override
  String get commonTryAgain => 'Try again';

  @override
  String get deferredLoadErrorTitle => 'This page didn’t load';

  @override
  String get deferredLoadErrorMessage => 'Check your connection and try again.';

  @override
  String get commonClose => 'Close';

  @override
  String get commonOr => 'or';

  @override
  String get commonSearch => 'Search';

  @override
  String get commonSearchStoresHint =>
      'Search Amazon.com.tr, Trendyol and Shein';

  @override
  String get commonClearSearch => 'Clear search';

  @override
  String get commonShowPassword => 'Show password';

  @override
  String get commonHidePassword => 'Hide password';

  @override
  String get commonPriceDropped => 'Price dropped';

  @override
  String get commonSale => 'Sale';

  @override
  String commonBuyOn(String store) {
    return 'Buy on $store';
  }

  @override
  String commonBuyOnFor(String store, String price) {
    return 'Buy on $store for $price';
  }

  @override
  String commonRemoveItem(String name) {
    return 'Remove $name';
  }

  @override
  String commonButtonLoading(String label) {
    return '$label, loading';
  }

  @override
  String commonButtonDone(String label) {
    return '$label, done';
  }

  @override
  String commonFromStore(String store) {
    return 'From $store';
  }

  @override
  String commonPriceLabel(String price) {
    return 'Price $price';
  }

  @override
  String commonPriceOnSaleLabel(String price, String was, int pct) {
    return 'Price $price, was $was, $pct percent off';
  }

  @override
  String commonPercentOff(int pct) {
    return '-$pct%';
  }

  @override
  String commonRatedOutOf5(String rating) {
    return 'Rated $rating out of 5';
  }

  @override
  String commonRatedOutOf5WithReviews(String rating, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews',
      one: '$count review',
    );
    return 'Rated $rating out of 5 from $_temp0';
  }

  @override
  String commonThousands(String value) {
    return '${value}k';
  }

  @override
  String commonEndsIn(int hours, int minutes) {
    return 'Ends in $hours hours $minutes minutes';
  }

  @override
  String commonBestSellerNumber(int rank) {
    return 'Best seller number $rank';
  }

  @override
  String commonStoreCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stores',
      one: '$count store',
    );
    return '$_temp0';
  }

  @override
  String commonProductCardLabel(String name, String price, String store) {
    return '$name, $price on $store';
  }

  @override
  String commonProductCardLabelDropped(
    String name,
    String price,
    String store,
  ) {
    return '$name, $price on $store, price dropped';
  }

  @override
  String commonProfilePicture(String name) {
    return '$name, profile picture';
  }

  @override
  String get productCopyLink => 'Copy link';

  @override
  String get productLinkCopied => 'Link copied.';

  @override
  String get productRemoveFromSaved => 'Remove from Saved';

  @override
  String get productSavedToast => 'Saved. Find it any time in Saved.';

  @override
  String get productRemovedToast => 'Removed from Saved.';

  @override
  String productBreadcrumb(String category, String subcategory, String title) {
    return 'Home  /  $category  /  $subcategory  /  $title';
  }

  @override
  String get productNotFoundTitle => 'We couldn’t find that product';

  @override
  String get productNotFoundMessage =>
      'It may have sold out everywhere or the link is out of date. Try searching for it instead.';

  @override
  String get productBackToHome => 'Back to home';

  @override
  String get productViewFront => 'Front view';

  @override
  String get productViewCloseUp => 'Close-up';

  @override
  String get productViewAngled => 'Angled view';

  @override
  String productArtLabel(String title, String view) {
    return '$title, $view';
  }

  @override
  String get productShowReviews => 'Show reviews';

  @override
  String get productCheapestAt => 'Cheapest at';

  @override
  String get productSoldBy => 'Sold by';

  @override
  String productOutOfStores(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stores',
      one: '$count store',
    );
    return 'out of $_temp0';
  }

  @override
  String productPriceDownFrom(String amount, String previous) {
    return 'Down $amount from $previous';
  }

  @override
  String get productDealEndsIn => 'Deal ends in';

  @override
  String get productColourLabel => 'Colour: ';

  @override
  String get productSize => 'Size';

  @override
  String productSizeOption(String size) {
    return 'Size $size';
  }

  @override
  String get productConfirmSize =>
      'You’ll confirm your size on the store’s site.';

  @override
  String get productTryOnModel => 'Try it on the model';

  @override
  String get productDeliveryNote =>
      'You pay and get delivery from the store itself. OnePress just finds you the best price.';

  @override
  String get productComparePrices => 'Compare prices';

  @override
  String productSamePiecePrices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count prices',
      one: '$count price',
    );
    return 'Same piece, $_temp0.';
  }

  @override
  String get productWhereToBuy => 'Where to buy it.';

  @override
  String productSavingNote(String store, String amount, String other) {
    return 'Buying at $store saves you $amount compared with $other.';
  }

  @override
  String get productPricesNote => 'Prices in Turkish lira.';

  @override
  String get productCheapest => 'Cheapest';

  @override
  String get productVisitStore => 'Visit store';

  @override
  String get productNotSoldHere => 'Not sold here';

  @override
  String get productTabDetails => 'Details';

  @override
  String get productTabReviews => 'Reviews';

  @override
  String get productTabSpecs => 'Specs';

  @override
  String get productSpecBrand => 'Brand';

  @override
  String get productSpecCategory => 'Category';

  @override
  String get productSpecSoldAt => 'Sold at';

  @override
  String productReviewsAcrossStores(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews across all stores',
      one: '$count review across all stores',
    );
    return '$_temp0';
  }

  @override
  String get productReviewsNote =>
      'Reviews are written by shoppers on each store’s site. Read them there before you buy.';

  @override
  String productReviewsOn(String store) {
    return 'Reviews on $store';
  }

  @override
  String get productStyleIt => 'Style it';

  @override
  String get productMoreLikeThis => 'More like this';

  @override
  String get productCompleteTheLook => 'Complete the look';

  @override
  String get productYouMightLike => 'You might also like';

  @override
  String productAtStore(String store) {
    return 'at $store';
  }

  @override
  String get productBuy => 'Buy';

  @override
  String get compareLoadErrorTitle => 'Couldn’t load these products';

  @override
  String get compareLoadErrorMessage => 'Check your connection and try again.';

  @override
  String get comparePickTitle => 'Pick 2 or 3 products to compare';

  @override
  String get comparePickMessage =>
      'In search results, tap the compare button on each product, then tap Compare.';

  @override
  String get compareGoToSearch => 'Go to search';

  @override
  String get compareSideBySide => 'Side by side';

  @override
  String get compareIntro =>
      'Every store’s price in Turkish lira. The best value in each row is highlighted.';

  @override
  String get compareDifferentTypesNote =>
      'These items are different types, so prices aren’t directly comparable.';

  @override
  String get compareRowBestPrice => 'Best price';

  @override
  String get compareLowestPrice => 'Lowest price';

  @override
  String get compareRowRating => 'Rating';

  @override
  String compareRatingReviews(String rating, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$rating · $count reviews',
      one: '$rating · $count review',
    );
    return '$_temp0';
  }

  @override
  String get compareRowCategory => 'Category';

  @override
  String get compareRowColours => 'Colours';

  @override
  String get compareRowSizes => 'Sizes';

  @override
  String compareBuyTitleOnFor(String title, String store, String price) {
    return 'Buy $title on $store for $price';
  }

  @override
  String compareTryTitleOnModel(String title) {
    return 'Try $title on the model';
  }

  @override
  String get compareAddProductHint => 'Add a product to compare';

  @override
  String get compareAddProduct => 'Add a product';

  @override
  String compareLimitToast(int max) {
    return 'You can compare up to $max products. Untick one first.';
  }

  @override
  String compareProductLabel(String name) {
    return 'Compare $name';
  }

  @override
  String get compareRemoveFrom => 'Remove from compare';

  @override
  String get compareAddTo => 'Add to compare';

  @override
  String compareRemoveNamed(String name) {
    return 'Remove $name from compare';
  }

  @override
  String compareSelectedCount(int count, int max) {
    return '$count of $max selected';
  }

  @override
  String get compareReady => 'Ready to compare';

  @override
  String comparePickMore(int count) {
    return 'Pick $count more to compare';
  }

  @override
  String get compareClear => 'Clear compare';

  @override
  String get compareTray => 'Compare tray';

  @override
  String get productLoadErrorTitle => 'This product didn’t load';

  @override
  String productPriceUpdated(String time) {
    return 'Updated $time';
  }

  @override
  String get productOutOfStock => 'Out of stock';

  @override
  String get amazonAlsoTitle => 'Also look on Amazon.com';

  @override
  String amazonAlsoBody(String query) {
    return 'See what Amazon.com has for “$query”. Prices and delivery are shown on Amazon. This is an affiliate link.';
  }

  @override
  String get amazonAlsoButton => 'Search Amazon.com';

  @override
  String get aliexpressAlsoTitle => 'Also look on AliExpress';

  @override
  String aliexpressAlsoBody(String query) {
    return 'See what AliExpress has for “$query”. Prices and delivery are shown on AliExpress. This is an affiliate link.';
  }

  @override
  String get aliexpressAlsoButton => 'Search AliExpress';

  @override
  String get reelRedSea => 'Red Sea';

  @override
  String get reelGulfOfAden => 'Gulf of Aden';

  @override
  String get reelIndianOcean => 'Indian Ocean';

  @override
  String get reelBabElMandeb => 'Bab-el-Mandeb';

  @override
  String get reelSeaTitle => 'Red Sea & Gulf of Aden';

  @override
  String get reelSeaBody =>
      'One of the world’s busiest shipping lanes, linking Europe and Asia, right on East Africa’s doorstep.';

  @override
  String get reelKenya =>
      'Mombasa, on the Indian Ocean, is East Africa’s biggest port.';

  @override
  String get reelDjibouti =>
      'Sits on the Bab-el-Mandeb strait, where the Red Sea meets the Gulf of Aden.';

  @override
  String get reelSomalia =>
      'Africa’s longest mainland coastline, along the Indian Ocean.';

  @override
  String get reelSomaliland => 'The port of Berbera faces the Gulf of Aden.';

  @override
  String get reelEthiopia =>
      'Landlocked: most of its trade goes through the port of Djibouti.';

  @override
  String get eagleTurkeyTitle => 'Türkiye';

  @override
  String get eagleTurkeyBody =>
      'Home. Trendyol and Türkiye’s own shops, right on your doorstep.';

  @override
  String get eagleEuropeTitle => 'Europe';

  @override
  String get eagleEuropeBody => 'The brands Europe loves, a short flight away.';

  @override
  String get eagleAmericaTitle => 'America';

  @override
  String get eagleAmericaBody => 'Amazon and the big American names.';

  @override
  String get eagleAfricaTitle => 'Africa';

  @override
  String get eagleAfricaBody =>
      'Crafts, colour and new brands from a rising continent.';

  @override
  String get eagleChinaTitle => 'China';

  @override
  String get eagleChinaBody => 'Shein and the newest trends from Asia.';

  @override
  String get eagleWorldTitle => 'The whole world';

  @override
  String get eagleWorldBody =>
      'One press brings the world’s shops home to you.';

  @override
  String get catWomen => 'Women';

  @override
  String get catMen => 'Men';

  @override
  String get catTech => 'Tech';

  @override
  String get catHome => 'Home';

  @override
  String get genderWomen => 'Women';

  @override
  String get genderMen => 'Men';

  @override
  String get genderUnisex => 'Unisex';

  @override
  String get subWomenDresses => 'Dresses';

  @override
  String get subWomenJeans => 'Jeans';

  @override
  String get subWomenActivewear => 'Activewear';

  @override
  String get subWomenHandbags => 'Handbags';

  @override
  String get subWomenShoes => 'Shoes';

  @override
  String get subWomenCoats => 'Coats & Jackets';

  @override
  String get subWomenSwimwear => 'Swimwear';

  @override
  String get subWomenBeauty => 'Beauty';

  @override
  String get subWomenClothing => 'Clothing';

  @override
  String get subWomenAccessories => 'Jewelry & Accessories';

  @override
  String get subMenJeans => 'Jeans';

  @override
  String get subMenShirts => 'Shirts & Tees';

  @override
  String get subMenOvershirts => 'Overshirts';

  @override
  String get subMenSportswear => 'Sportswear';

  @override
  String get subMenShoes => 'Shoes';

  @override
  String get subMenWatches => 'Watches';

  @override
  String get subMenAccessories => 'Wallets & Accessories';

  @override
  String get subMenGrooming => 'Grooming';

  @override
  String get subMenCoats => 'Coats & Jackets';

  @override
  String get subMenClothing => 'Clothing';

  @override
  String get subTechAudio => 'Earbuds & Headphones';

  @override
  String get subTechSmartwatches => 'Smartwatches';

  @override
  String get subTechPhoneAccessories => 'Phone Accessories';

  @override
  String get subTechChargers => 'Chargers & Power Banks';

  @override
  String get subTechSpeakers => 'Speakers';

  @override
  String get subTechGadgets => 'Projectors & Gadgets';

  @override
  String get subHomeLamps => 'Lamps';

  @override
  String get subHomeBedding => 'Bedding';

  @override
  String get subHomeKitchen => 'Kitchen';

  @override
  String get subHomeStorage => 'Storage';

  @override
  String get subHomeDecor => 'Decor & Candles';

  @override
  String get subHomeOutdoor => 'Outdoor & Sports';

  @override
  String get sortRelevance => 'Best match';

  @override
  String get sortPriceLow => 'Price: low to high';

  @override
  String get sortPriceHigh => 'Price: high to low';

  @override
  String get sortRating => 'Top rated';

  @override
  String get slotBottom => 'Bottoms';

  @override
  String get slotTop => 'Tops & dresses';

  @override
  String get slotShoes => 'Shoes';

  @override
  String get garmentShirt => 'Shirt';

  @override
  String get garmentTee => 'Tee';

  @override
  String get garmentKnit => 'Knit';

  @override
  String get garmentDress => 'Dress';

  @override
  String get garmentRobe => 'Abaya / robe';

  @override
  String get garmentTrousers => 'Trousers';

  @override
  String get garmentSkirt => 'Skirt';

  @override
  String get garmentShorts => 'Shorts';

  @override
  String get garmentSneakers => 'Sneakers';

  @override
  String get garmentBoots => 'Boots';

  @override
  String get skinLight => 'Light';

  @override
  String get skinLightMedium => 'Light medium';

  @override
  String get skinMedium => 'Medium';

  @override
  String get skinMediumDeep => 'Medium deep';

  @override
  String get skinDeep => 'Deep';

  @override
  String get figureWoman => 'Woman';

  @override
  String get figureMan => 'Man';

  @override
  String get hairBlack => 'Black';

  @override
  String get hairBrunette => 'Brunette';

  @override
  String get hairBlonde => 'Blonde';

  @override
  String get hairAuburn => 'Auburn';

  @override
  String get hairPlatinum => 'Platinum';

  @override
  String get hairstyleLong => 'Long';

  @override
  String get hairstyleBob => 'Bob';

  @override
  String get hairstyleShort => 'Short';

  @override
  String get hairstyleMedium => 'Medium';

  @override
  String get hairstylePonytail => 'Ponytail';

  @override
  String get hairstyleBraid => 'Braid';

  @override
  String get hairstyleSwept => 'Swept';

  @override
  String get hairstyleAfro => 'Afro';

  @override
  String get colourEcru => 'Ecru';

  @override
  String get colourWhite => 'White';

  @override
  String get colourBlack => 'Black';

  @override
  String get colourCamel => 'Camel';

  @override
  String get colourDenim => 'Denim';

  @override
  String get colourStone => 'Stone';

  @override
  String get colourOlive => 'Olive';

  @override
  String get colourNavy => 'Navy';

  @override
  String get colourSand => 'Sand';

  @override
  String get colourSage => 'Sage';

  @override
  String get colourRust => 'Rust';

  @override
  String get colourBlush => 'Blush';

  @override
  String get colourCocoa => 'Cocoa';

  @override
  String get colourSilver => 'Silver';

  @override
  String get colourGold => 'Gold';

  @override
  String get colourAmber => 'Amber';

  @override
  String get colourCharcoal => 'Charcoal';

  @override
  String get colourTerracotta => 'Terracotta';

  @override
  String get colourEmerald => 'Emerald';

  @override
  String get colourBurgundy => 'Burgundy';

  @override
  String get colourLilac => 'Lilac';

  @override
  String get colourIvory => 'Ivory';

  @override
  String get styleMinimal => 'Minimal';

  @override
  String get styleClassic => 'Classic';

  @override
  String get styleSmartCasual => 'Smart casual';

  @override
  String get styleStreetwear => 'Streetwear';

  @override
  String get styleModest => 'Modest';

  @override
  String get styleAthleisure => 'Athleisure';

  @override
  String get styleBoho => 'Boho';

  @override
  String get slotJacket => 'Jackets';

  @override
  String get slotAccessory => 'Accessories';

  @override
  String get commonLoading => 'Loading';

  @override
  String get siteMaintenanceTitle => 'We\'ll be right back';

  @override
  String get siteMaintenanceBody =>
      'OnePress is being updated. Please try again in a little while.';

  @override
  String get siteCookieText =>
      'OnePress uses your browser\'s storage to remember your settings and to count visits without personal data.';

  @override
  String get siteCookieOk => 'OK';

  @override
  String get siteCookieMore => 'Privacy';

  @override
  String get siteNewsletterTitle => 'Deals in your inbox';

  @override
  String get siteNewsletterBody =>
      'Price drops and new coupons, about once a week. Unsubscribe any time.';

  @override
  String get siteNewsletterButton => 'Subscribe';

  @override
  String get siteNewsletterConsent =>
      'I agree to receive emails from OnePress and have read the privacy notice.';

  @override
  String get siteNewsletterThanks => 'Thanks! You\'re subscribed.';

  @override
  String get siteNewsletterNeedConsent => 'Please tick the box to agree first.';

  @override
  String get siteContactTitle => 'Send us a message';

  @override
  String get siteContactName => 'Your name';

  @override
  String get siteContactSubject => 'Subject';

  @override
  String get siteContactMessage => 'Message';

  @override
  String get siteContactSend => 'Send';

  @override
  String get siteContactSent => 'Thanks! We\'ll answer by email.';

  @override
  String get siteContactNeedMessage => 'Please write a message.';

  @override
  String get siteSendFailed => 'That didn\'t work. Please try again.';

  @override
  String get siteCouponsTitle => 'Coupons and deals';

  @override
  String get siteCouponsSubtitle =>
      'Codes and offers from the stores, checked by us.';

  @override
  String get siteCouponCopy => 'Copy code';

  @override
  String get siteCouponCopied => 'Code copied';

  @override
  String siteCouponEnds(String date) {
    return 'Ends $date';
  }

  @override
  String get siteCouponOpen => 'Go to store';

  @override
  String get siteFeaturedTitle => 'Our picks';

  @override
  String get siteFeaturedSubtitle => 'Chosen by the OnePress team.';

  @override
  String get siteCampaignEndedTitle => 'This campaign has ended';

  @override
  String get siteCampaignEndedBody =>
      'Have a look at today\'s trending products instead.';

  @override
  String get siteFaq => 'FAQ';

  @override
  String get countryPickerTitle => 'Where do you live?';

  @override
  String get countryPickerBody =>
      'We’ll show clothes that deliver to your country.';

  @override
  String get countryButtonTooltip => 'Delivery country';

  @override
  String get countryKenya => 'Kenya';

  @override
  String get countryDjibouti => 'Djibouti';

  @override
  String get countrySomalia => 'Somalia';

  @override
  String get countrySomaliland => 'Somaliland';

  @override
  String get countryEthiopia => 'Ethiopia';
}
