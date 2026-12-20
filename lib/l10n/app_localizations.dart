import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_so.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('fr'),
    Locale('so'),
    Locale('tr'),
  ];

  /// No description provided for @accountEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountEyebrow;

  /// No description provided for @accountTitleDesktop.
  ///
  /// In en, this message translates to:
  /// **'Account and settings'**
  String get accountTitleDesktop;

  /// No description provided for @accountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountTitle;

  /// No description provided for @accountGuestName.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get accountGuestName;

  /// No description provided for @accountShopperName.
  ///
  /// In en, this message translates to:
  /// **'Shopper'**
  String get accountShopperName;

  /// No description provided for @accountBrowsingAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Browsing as a guest'**
  String get accountBrowsingAsGuest;

  /// No description provided for @accountYourStyle.
  ///
  /// In en, this message translates to:
  /// **'Your style'**
  String get accountYourStyle;

  /// No description provided for @accountLogInOrCreate.
  ///
  /// In en, this message translates to:
  /// **'Log in or create account'**
  String get accountLogInOrCreate;

  /// No description provided for @accountEditProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get accountEditProfile;

  /// No description provided for @accountGroupAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountGroupAccount;

  /// No description provided for @accountPersonalDetails.
  ///
  /// In en, this message translates to:
  /// **'Personal details'**
  String get accountPersonalDetails;

  /// No description provided for @accountLogInToAddDetails.
  ///
  /// In en, this message translates to:
  /// **'Log in to add your details'**
  String get accountLogInToAddDetails;

  /// No description provided for @accountPreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get accountPreferences;

  /// Preferences row subtitle.
  ///
  /// In en, this message translates to:
  /// **'Size {clothing} · Shoes EU {shoe}'**
  String accountSizesSummary(String clothing, String shoe);

  /// No description provided for @accountPreferredStores.
  ///
  /// In en, this message translates to:
  /// **'Preferred stores'**
  String get accountPreferredStores;

  /// No description provided for @accountGroupNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get accountGroupNotifications;

  /// No description provided for @accountPriceDropAlerts.
  ///
  /// In en, this message translates to:
  /// **'Price-drop alerts'**
  String get accountPriceDropAlerts;

  /// No description provided for @accountPriceDropAlertsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tell me when saved items get cheaper'**
  String get accountPriceDropAlertsSubtitle;

  /// No description provided for @accountAlertsNeedEmail.
  ///
  /// In en, this message translates to:
  /// **'We need somewhere to send your alerts. Log in, or leave your email and we’ll tell you when a saved item gets cheaper.'**
  String get accountAlertsNeedEmail;

  /// No description provided for @accountAlertsTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on alerts'**
  String get accountAlertsTurnOn;

  /// No description provided for @accountAlertsLogIn.
  ///
  /// In en, this message translates to:
  /// **'Log in instead'**
  String get accountAlertsLogIn;

  /// No description provided for @accountPriceDropAlertsOn.
  ///
  /// In en, this message translates to:
  /// **'Price-drop alerts on'**
  String get accountPriceDropAlertsOn;

  /// No description provided for @accountPriceDropAlertsOff.
  ///
  /// In en, this message translates to:
  /// **'Price-drop alerts off'**
  String get accountPriceDropAlertsOff;

  /// No description provided for @accountGroupAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get accountGroupAppearance;

  /// No description provided for @accountDarkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get accountDarkMode;

  /// No description provided for @accountDarkModeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Easier on the eyes at night'**
  String get accountDarkModeSubtitle;

  /// No description provided for @accountLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get accountLanguage;

  /// No description provided for @accountGroupSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get accountGroupSupport;

  /// No description provided for @accountHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get accountHelp;

  /// No description provided for @accountHelpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Payments, delivery and returns'**
  String get accountHelpSubtitle;

  /// No description provided for @accountContactUs.
  ///
  /// In en, this message translates to:
  /// **'Contact us'**
  String get accountContactUs;

  /// No description provided for @accountContactUsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We reply within two working days'**
  String get accountContactUsSubtitle;

  /// No description provided for @accountAboutOnePress.
  ///
  /// In en, this message translates to:
  /// **'About OnePress'**
  String get accountAboutOnePress;

  /// No description provided for @accountAboutSubtitle.
  ///
  /// In en, this message translates to:
  /// **'How it works and how we’re paid'**
  String get accountAboutSubtitle;

  /// No description provided for @accountGroupLegal.
  ///
  /// In en, this message translates to:
  /// **'Legal'**
  String get accountGroupLegal;

  /// No description provided for @accountPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get accountPrivacyPolicy;

  /// No description provided for @accountTermsOfUse.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get accountTermsOfUse;

  /// No description provided for @accountAffiliateDisclosure.
  ///
  /// In en, this message translates to:
  /// **'Affiliate disclosure'**
  String get accountAffiliateDisclosure;

  /// No description provided for @accountLogIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get accountLogIn;

  /// No description provided for @accountLogOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get accountLogOut;

  /// No description provided for @accountDetailsUpdated.
  ///
  /// In en, this message translates to:
  /// **'Details updated'**
  String get accountDetailsUpdated;

  /// No description provided for @accountName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get accountName;

  /// No description provided for @accountEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get accountEmail;

  /// No description provided for @accountSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get accountSaveChanges;

  /// No description provided for @accountSizesIntro.
  ///
  /// In en, this message translates to:
  /// **'We’ll pre-select these sizes on product pages.'**
  String get accountSizesIntro;

  /// No description provided for @accountClothingSize.
  ///
  /// In en, this message translates to:
  /// **'Clothing size'**
  String get accountClothingSize;

  /// No description provided for @accountShoeSize.
  ///
  /// In en, this message translates to:
  /// **'Shoe size (EU)'**
  String get accountShoeSize;

  /// No description provided for @accountStoresIntro.
  ///
  /// In en, this message translates to:
  /// **'Search and compare prices from these stores. Keep at least one on.'**
  String get accountStoresIntro;

  /// No description provided for @accountKeepOneStore.
  ///
  /// In en, this message translates to:
  /// **'Keep at least one store on.'**
  String get accountKeepOneStore;

  /// No description provided for @accountFaqPayQuestion.
  ///
  /// In en, this message translates to:
  /// **'Where do I pay?'**
  String get accountFaqPayQuestion;

  /// No description provided for @accountFaqPayAnswer.
  ///
  /// In en, this message translates to:
  /// **'On the store’s own site. OnePress finds the item and the best price, then the “Buy on …” button opens Amazon.com.tr, Trendyol or Shein to check out.'**
  String get accountFaqPayAnswer;

  /// No description provided for @accountFaqMoneyQuestion.
  ///
  /// In en, this message translates to:
  /// **'How does OnePress make money?'**
  String get accountFaqMoneyQuestion;

  /// No description provided for @accountFaqMoneyAnswer.
  ///
  /// In en, this message translates to:
  /// **'Stores may pay us a small commission when you buy through our links. It never changes the price you pay.'**
  String get accountFaqMoneyAnswer;

  /// No description provided for @accountFaqAlertsQuestion.
  ///
  /// In en, this message translates to:
  /// **'How do price-drop alerts work?'**
  String get accountFaqAlertsQuestion;

  /// No description provided for @accountFaqAlertsAnswer.
  ///
  /// In en, this message translates to:
  /// **'Save an item with the heart. If its price drops at any of the three stores, we’ll let you know.'**
  String get accountFaqAlertsAnswer;

  /// No description provided for @accountFaqReturnsQuestion.
  ///
  /// In en, this message translates to:
  /// **'Returns and delivery'**
  String get accountFaqReturnsQuestion;

  /// No description provided for @accountFaqReturnsAnswer.
  ///
  /// In en, this message translates to:
  /// **'Each store handles its own delivery and returns. Check the store’s policy before you buy.'**
  String get accountFaqReturnsAnswer;

  /// No description provided for @loginErrorNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter your name.'**
  String get loginErrorNameEmpty;

  /// No description provided for @loginErrorEmailEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address.'**
  String get loginErrorEmailEmpty;

  /// No description provided for @loginErrorEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'That email doesn’t look right. Check it and try again.'**
  String get loginErrorEmailInvalid;

  /// No description provided for @loginErrorPasswordEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get loginErrorPasswordEmpty;

  /// No description provided for @loginErrorPasswordShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters.'**
  String get loginErrorPasswordShort;

  /// No description provided for @authErrorWrongCredentials.
  ///
  /// In en, this message translates to:
  /// **'That email and password don’t match. Check them and try again.'**
  String get authErrorWrongCredentials;

  /// No description provided for @authErrorEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'There’s already an account with this email. Log in instead.'**
  String get authErrorEmailInUse;

  /// No description provided for @authErrorWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'That password is too easy to guess. Try a longer one.'**
  String get authErrorWeakPassword;

  /// No description provided for @authErrorTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Wait a moment, then try again.'**
  String get authErrorTooManyRequests;

  /// No description provided for @authErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No connection. Check your internet and try again.'**
  String get authErrorNetwork;

  /// No description provided for @authErrorDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account has been turned off. Contact support for help.'**
  String get authErrorDisabled;

  /// No description provided for @authErrorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get authErrorUnknown;

  /// No description provided for @loginContinueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get loginContinueWithGoogle;

  /// No description provided for @authErrorGoogleUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in isn’t available right now. Use your email instead.'**
  String get authErrorGoogleUnavailable;

  /// No description provided for @loginWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}.'**
  String loginWelcome(String name);

  /// No description provided for @loginHeroTitleSplit.
  ///
  /// In en, this message translates to:
  /// **'Your whole look,\none press away.'**
  String get loginHeroTitleSplit;

  /// No description provided for @loginHeroBodySplit.
  ///
  /// In en, this message translates to:
  /// **'Search Amazon.com.tr, Trendyol and Shein in one place, dress the model and buy the whole look.'**
  String get loginHeroBodySplit;

  /// No description provided for @loginHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Your whole look, one press away.'**
  String get loginHeroTitle;

  /// No description provided for @loginHeroBody.
  ///
  /// In en, this message translates to:
  /// **'Amazon.com.tr, Trendyol and Shein in one place.'**
  String get loginHeroBody;

  /// No description provided for @loginSwitchToLightMode.
  ///
  /// In en, this message translates to:
  /// **'Switch to light mode'**
  String get loginSwitchToLightMode;

  /// No description provided for @loginSwitchToDarkMode.
  ///
  /// In en, this message translates to:
  /// **'Switch to dark mode'**
  String get loginSwitchToDarkMode;

  /// No description provided for @loginSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get loginSkip;

  /// No description provided for @loginSkipForNow.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get loginSkipForNow;

  /// No description provided for @loginWelcomeNew.
  ///
  /// In en, this message translates to:
  /// **'Welcome to OnePress, {name}.'**
  String loginWelcomeNew(String name);

  /// No description provided for @loginWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back, {name}.'**
  String loginWelcomeBack(String name);

  /// No description provided for @loginResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get loginResetTitle;

  /// No description provided for @loginResetSent.
  ///
  /// In en, this message translates to:
  /// **'Reset link sent to {email}.'**
  String loginResetSent(String email);

  /// No description provided for @loginEyebrowNew.
  ///
  /// In en, this message translates to:
  /// **'New to OnePress'**
  String get loginEyebrowNew;

  /// No description provided for @loginEyebrowWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginEyebrowWelcomeBack;

  /// No description provided for @loginTitleSignUp.
  ///
  /// In en, this message translates to:
  /// **'Create your account.'**
  String get loginTitleSignUp;

  /// No description provided for @loginTitleLogIn.
  ///
  /// In en, this message translates to:
  /// **'Log in to OnePress.'**
  String get loginTitleLogIn;

  /// No description provided for @loginIntroSignUp.
  ///
  /// In en, this message translates to:
  /// **'Save looks, get price-drop alerts and pick up where you left off on any device.'**
  String get loginIntroSignUp;

  /// No description provided for @loginIntroLogIn.
  ///
  /// In en, this message translates to:
  /// **'Your saved looks and price alerts are waiting.'**
  String get loginIntroLogIn;

  /// No description provided for @loginName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get loginName;

  /// No description provided for @loginNameHint.
  ///
  /// In en, this message translates to:
  /// **'What should we call you?'**
  String get loginNameHint;

  /// No description provided for @loginEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get loginEmail;

  /// No description provided for @loginEmailHint.
  ///
  /// In en, this message translates to:
  /// **'you@example.com'**
  String get loginEmailHint;

  /// No description provided for @loginPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginPassword;

  /// No description provided for @loginPasswordHintNew.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get loginPasswordHintNew;

  /// No description provided for @loginPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Your password'**
  String get loginPasswordHint;

  /// No description provided for @loginTabLogIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get loginTabLogIn;

  /// No description provided for @loginTabSignUp.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get loginTabSignUp;

  /// No description provided for @loginForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get loginForgotPassword;

  /// No description provided for @loginSubmitSignUp.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get loginSubmitSignUp;

  /// No description provided for @loginSubmitLogIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get loginSubmitLogIn;

  /// No description provided for @loginContinueAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Continue as guest'**
  String get loginContinueAsGuest;

  /// Sentence around two links: prefix + Terms + and + Privacy + suffix. Keep spaces.
  ///
  /// In en, this message translates to:
  /// **'By continuing you agree to the OnePress '**
  String get loginLegalPrefix;

  /// No description provided for @loginLegalTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get loginLegalTerms;

  /// No description provided for @loginLegalAnd.
  ///
  /// In en, this message translates to:
  /// **' and '**
  String get loginLegalAnd;

  /// No description provided for @loginLegalPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get loginLegalPrivacy;

  /// Ends the legal sentence; keep the trailing space.
  ///
  /// In en, this message translates to:
  /// **'. '**
  String get loginLegalSuffix;

  /// No description provided for @loginLegalStoreSite.
  ///
  /// In en, this message translates to:
  /// **'Every purchase happens on the store’s own site.'**
  String get loginLegalStoreSite;

  /// No description provided for @loginAdminLink.
  ///
  /// In en, this message translates to:
  /// **'Admin sign-in'**
  String get loginAdminLink;

  /// No description provided for @loginResetIntro.
  ///
  /// In en, this message translates to:
  /// **'Enter the email you signed up with and we’ll send you a link to set a new password.'**
  String get loginResetIntro;

  /// No description provided for @loginSendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get loginSendResetLink;

  /// No description provided for @loginModelIllustration.
  ///
  /// In en, this message translates to:
  /// **'Illustration of a model wearing a complete look'**
  String get loginModelIllustration;

  /// No description provided for @savedLoadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load your saved items'**
  String get savedLoadErrorTitle;

  /// No description provided for @savedLoadErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get savedLoadErrorMessage;

  /// No description provided for @savedTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get savedTryAgain;

  /// No description provided for @savedEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Your list'**
  String get savedEyebrow;

  /// No description provided for @savedTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get savedTitle;

  /// No description provided for @savedItemsTab.
  ///
  /// In en, this message translates to:
  /// **'Items ({count})'**
  String savedItemsTab(int count);

  /// No description provided for @savedLooksTab.
  ///
  /// In en, this message translates to:
  /// **'Looks ({count})'**
  String savedLooksTab(int count);

  /// No description provided for @savedItemsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing saved yet'**
  String get savedItemsEmptyTitle;

  /// No description provided for @savedItemsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart on anything you like. We’ll keep it here and tell you when the price drops.'**
  String get savedItemsEmptyMessage;

  /// No description provided for @savedStartBrowsing.
  ///
  /// In en, this message translates to:
  /// **'Start browsing'**
  String get savedStartBrowsing;

  /// No description provided for @savedPriceDropBanner.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} item dropped in price. You’d save {savings} buying now.} other{{count} items dropped in price. You’d save {savings} buying now.}}'**
  String savedPriceDropBanner(int count, String savings);

  /// No description provided for @savedItemsSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} item · cheapest total {total}} other{{count} items · cheapest total {total}}}'**
  String savedItemsSummary(int count, String total);

  /// No description provided for @savedCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get savedCompare;

  /// No description provided for @savedRemoveItem.
  ///
  /// In en, this message translates to:
  /// **'Remove {title} from Saved'**
  String savedRemoveItem(String title);

  /// No description provided for @savedRemovedToast.
  ///
  /// In en, this message translates to:
  /// **'Removed from Saved.'**
  String get savedRemovedToast;

  /// No description provided for @savedUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get savedUndo;

  /// No description provided for @savedLooksEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No saved looks yet'**
  String get savedLooksEmptyTitle;

  /// No description provided for @savedLooksEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Dress the model in the Outfit Builder and tap Save look. Your looks will wait for you here.'**
  String get savedLooksEmptyMessage;

  /// No description provided for @savedOpenOutfitBuilder.
  ///
  /// In en, this message translates to:
  /// **'Open Outfit Builder'**
  String get savedOpenOutfitBuilder;

  /// No description provided for @savedDeleteLook.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}'**
  String savedDeleteLook(String name);

  /// No description provided for @savedLookDeleted.
  ///
  /// In en, this message translates to:
  /// **'{name} deleted.'**
  String savedLookDeleted(String name);

  /// No description provided for @savedLookFromStores.
  ///
  /// In en, this message translates to:
  /// **'from {stores}'**
  String savedLookFromStores(String stores);

  /// No description provided for @savedOpenLook.
  ///
  /// In en, this message translates to:
  /// **'Open look'**
  String get savedOpenLook;

  /// No description provided for @splashSemanticLabel.
  ///
  /// In en, this message translates to:
  /// **'OnePress. Shopping in one press.'**
  String get splashSemanticLabel;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Shopping in one press.'**
  String get splashTagline;

  /// No description provided for @notFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t find that page'**
  String get notFoundTitle;

  /// No description provided for @notFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'The link may be old or mistyped. Search for what you wanted, or start again from the home page.'**
  String get notFoundMessage;

  /// No description provided for @notFoundGoHome.
  ///
  /// In en, this message translates to:
  /// **'Go to home'**
  String get notFoundGoHome;

  /// No description provided for @notFoundSearchProducts.
  ///
  /// In en, this message translates to:
  /// **'Search products'**
  String get notFoundSearchProducts;

  /// No description provided for @admLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get admLoading;

  /// No description provided for @admErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get admErrorTitle;

  /// No description provided for @admErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load this. Check your connection and try again.'**
  String get admErrorMessage;

  /// No description provided for @admErrorDeniedTitle.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have access'**
  String get admErrorDeniedTitle;

  /// No description provided for @admErrorDeniedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your role doesn\'t allow this. Ask an owner if you need it.'**
  String get admErrorDeniedMessage;

  /// No description provided for @admErrorWithDetail.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save: {detail}'**
  String admErrorWithDetail(String detail);

  /// No description provided for @admCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get admCancel;

  /// No description provided for @admDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get admDelete;

  /// No description provided for @admSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get admSaved;

  /// No description provided for @admMissing.
  ///
  /// In en, this message translates to:
  /// **'missing'**
  String get admMissing;

  /// No description provided for @admPickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get admPickDate;

  /// No description provided for @admClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get admClear;

  /// No description provided for @admColumns.
  ///
  /// In en, this message translates to:
  /// **'Columns'**
  String get admColumns;

  /// No description provided for @admDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get admDone;

  /// No description provided for @admSearchTable.
  ///
  /// In en, this message translates to:
  /// **'Search…'**
  String get admSearchTable;

  /// No description provided for @admExportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get admExportCsv;

  /// No description provided for @admSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String admSelectedCount(int count);

  /// No description provided for @admClearSelection.
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get admClearSelection;

  /// No description provided for @admEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get admEmptyTitle;

  /// No description provided for @admEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'When there is something to show, it will appear here.'**
  String get admEmptyMessage;

  /// No description provided for @admNoMatches.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches “{query}”.'**
  String admNoMatches(String query);

  /// No description provided for @admPageRange.
  ///
  /// In en, this message translates to:
  /// **'{from}–{to} of {total}'**
  String admPageRange(String from, String to, String total);

  /// No description provided for @admPrevPage.
  ///
  /// In en, this message translates to:
  /// **'Previous page'**
  String get admPrevPage;

  /// No description provided for @admNextPage.
  ///
  /// In en, this message translates to:
  /// **'Next page'**
  String get admNextPage;

  /// No description provided for @admPanelTitle.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get admPanelTitle;

  /// No description provided for @admNavOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get admNavOverview;

  /// No description provided for @admNavDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get admNavDashboard;

  /// No description provided for @admNavReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get admNavReports;

  /// No description provided for @admNavCatalog.
  ///
  /// In en, this message translates to:
  /// **'Catalog'**
  String get admNavCatalog;

  /// No description provided for @admNavProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get admNavProducts;

  /// No description provided for @admNavCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get admNavCategories;

  /// No description provided for @admNavCollections.
  ///
  /// In en, this message translates to:
  /// **'Collections'**
  String get admNavCollections;

  /// No description provided for @admNavBrands.
  ///
  /// In en, this message translates to:
  /// **'Brands'**
  String get admNavBrands;

  /// No description provided for @admNavContent.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get admNavContent;

  /// No description provided for @admNavHome.
  ///
  /// In en, this message translates to:
  /// **'Home page'**
  String get admNavHome;

  /// No description provided for @admNavPages.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get admNavPages;

  /// No description provided for @admNavSeo.
  ///
  /// In en, this message translates to:
  /// **'SEO'**
  String get admNavSeo;

  /// No description provided for @admNavTranslations.
  ///
  /// In en, this message translates to:
  /// **'Translations'**
  String get admNavTranslations;

  /// No description provided for @admNavMarketing.
  ///
  /// In en, this message translates to:
  /// **'Marketing'**
  String get admNavMarketing;

  /// No description provided for @admNavCoupons.
  ///
  /// In en, this message translates to:
  /// **'Deals & coupons'**
  String get admNavCoupons;

  /// No description provided for @admNavCampaigns.
  ///
  /// In en, this message translates to:
  /// **'Campaigns'**
  String get admNavCampaigns;

  /// No description provided for @admNavNewsletter.
  ///
  /// In en, this message translates to:
  /// **'Newsletter'**
  String get admNavNewsletter;

  /// No description provided for @admNavNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get admNavNotifications;

  /// No description provided for @admNavStoresGroup.
  ///
  /// In en, this message translates to:
  /// **'Stores'**
  String get admNavStoresGroup;

  /// No description provided for @admNavStores.
  ///
  /// In en, this message translates to:
  /// **'Stores & sync'**
  String get admNavStores;

  /// No description provided for @admNavEarnings.
  ///
  /// In en, this message translates to:
  /// **'Clicks & earnings'**
  String get admNavEarnings;

  /// No description provided for @admNavSyncLogs.
  ///
  /// In en, this message translates to:
  /// **'Sync logs'**
  String get admNavSyncLogs;

  /// No description provided for @admNavPeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get admNavPeople;

  /// No description provided for @admNavUsers.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get admNavUsers;

  /// No description provided for @admNavLogins.
  ///
  /// In en, this message translates to:
  /// **'Login history'**
  String get admNavLogins;

  /// No description provided for @admNavSupport.
  ///
  /// In en, this message translates to:
  /// **'Support inbox'**
  String get admNavSupport;

  /// No description provided for @admNavTeam.
  ///
  /// In en, this message translates to:
  /// **'Admin team'**
  String get admNavTeam;

  /// No description provided for @admNavSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get admNavSystem;

  /// No description provided for @admNavSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get admNavSettings;

  /// No description provided for @admNavAudit.
  ///
  /// In en, this message translates to:
  /// **'Audit log'**
  String get admNavAudit;

  /// No description provided for @admExpandMenu.
  ///
  /// In en, this message translates to:
  /// **'Expand menu'**
  String get admExpandMenu;

  /// No description provided for @admCollapseMenu.
  ///
  /// In en, this message translates to:
  /// **'Collapse menu'**
  String get admCollapseMenu;

  /// No description provided for @admOpenMenu.
  ///
  /// In en, this message translates to:
  /// **'Open menu'**
  String get admOpenMenu;

  /// No description provided for @admSignedOutIdle.
  ///
  /// In en, this message translates to:
  /// **'You were signed out after 30 minutes without activity.'**
  String get admSignedOutIdle;

  /// No description provided for @admSearchProducts.
  ///
  /// In en, this message translates to:
  /// **'Search products…'**
  String get admSearchProducts;

  /// No description provided for @admLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get admLanguage;

  /// No description provided for @admLightMode.
  ///
  /// In en, this message translates to:
  /// **'Light mode'**
  String get admLightMode;

  /// No description provided for @admDarkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get admDarkMode;

  /// No description provided for @admNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get admNotifications;

  /// No description provided for @admNoNotifications.
  ///
  /// In en, this message translates to:
  /// **'Nothing needs you right now.'**
  String get admNoNotifications;

  /// No description provided for @admAlertNewMessage.
  ///
  /// In en, this message translates to:
  /// **'New support message'**
  String get admAlertNewMessage;

  /// No description provided for @admAlertSyncError.
  ///
  /// In en, this message translates to:
  /// **'Sync error'**
  String get admAlertSyncError;

  /// No description provided for @admProfileMenu.
  ///
  /// In en, this message translates to:
  /// **'Your account'**
  String get admProfileMenu;

  /// No description provided for @admTwoStep.
  ///
  /// In en, this message translates to:
  /// **'Two-step verification'**
  String get admTwoStep;

  /// No description provided for @admOpenShop.
  ///
  /// In en, this message translates to:
  /// **'Open the shop'**
  String get admOpenShop;

  /// No description provided for @admSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get admSignOut;

  /// No description provided for @admRoleOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get admRoleOwner;

  /// No description provided for @admRoleManager.
  ///
  /// In en, this message translates to:
  /// **'Manager'**
  String get admRoleManager;

  /// No description provided for @admRoleEditor.
  ///
  /// In en, this message translates to:
  /// **'Editor'**
  String get admRoleEditor;

  /// No description provided for @admRoleSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get admRoleSupport;

  /// No description provided for @admRoleViewer.
  ///
  /// In en, this message translates to:
  /// **'Viewer'**
  String get admRoleViewer;

  /// No description provided for @admLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Admin sign-in'**
  String get admLoginTitle;

  /// No description provided for @admLoginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'For the OnePress team only.'**
  String get admLoginSubtitle;

  /// No description provided for @admLoginWrong.
  ///
  /// In en, this message translates to:
  /// **'That email and password don\'t match.'**
  String get admLoginWrong;

  /// No description provided for @admLoginTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in 15 minutes.'**
  String get admLoginTooMany;

  /// No description provided for @admLoginLockedUntil.
  ///
  /// In en, this message translates to:
  /// **'This account is locked after too many failed attempts. Try again after {time}.'**
  String admLoginLockedUntil(String time);

  /// No description provided for @admLoginNotAdmin.
  ///
  /// In en, this message translates to:
  /// **'This account has no admin access.'**
  String get admLoginNotAdmin;

  /// No description provided for @admLoginBadCode.
  ///
  /// In en, this message translates to:
  /// **'That code isn\'t right. Check your authenticator app and try again.'**
  String get admLoginBadCode;

  /// No description provided for @admLoginNetwork.
  ///
  /// In en, this message translates to:
  /// **'No connection. Check your internet and try again.'**
  String get admLoginNetwork;

  /// No description provided for @admLoginUnknown.
  ///
  /// In en, this message translates to:
  /// **'Sign-in didn\'t work. Please try again.'**
  String get admLoginUnknown;

  /// No description provided for @admLoginNeedMfa.
  ///
  /// In en, this message translates to:
  /// **'Please sign in again with your two-step code.'**
  String get admLoginNeedMfa;

  /// No description provided for @admMfaEnterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code from your authenticator app.'**
  String get admMfaEnterCode;

  /// No description provided for @admMfaCode.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get admMfaCode;

  /// No description provided for @admMfaNoApp.
  ///
  /// In en, this message translates to:
  /// **'This account uses a second step this panel doesn\'t support yet. Ask an owner to reset it.'**
  String get admMfaNoApp;

  /// No description provided for @admVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get admVerify;

  /// No description provided for @admEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get admEmail;

  /// No description provided for @admPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get admPassword;

  /// No description provided for @admSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get admSignIn;

  /// No description provided for @admMfaRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up two-step verification'**
  String get admMfaRequiredTitle;

  /// No description provided for @admMfaIntro.
  ///
  /// In en, this message translates to:
  /// **'Owners and managers sign in with a password and a code from an authenticator app (Google Authenticator, Microsoft Authenticator, 1Password…). It keeps the shop safe even if a password leaks.'**
  String get admMfaIntro;

  /// No description provided for @admMfaStart.
  ///
  /// In en, this message translates to:
  /// **'Show the QR code'**
  String get admMfaStart;

  /// No description provided for @admMfaScan.
  ///
  /// In en, this message translates to:
  /// **'Scan this code with your authenticator app, then type the 6-digit code it shows.'**
  String get admMfaScan;

  /// No description provided for @admMfaKeyInstead.
  ///
  /// In en, this message translates to:
  /// **'Can\'t scan? Type this key into the app instead:'**
  String get admMfaKeyInstead;

  /// No description provided for @admMfaDone.
  ///
  /// In en, this message translates to:
  /// **'Two-step verification is on'**
  String get admMfaDone;

  /// No description provided for @admMfaSignInAgain.
  ///
  /// In en, this message translates to:
  /// **'Sign in again to finish: this time you\'ll be asked for the code.'**
  String get admMfaSignInAgain;

  /// No description provided for @admMfaRecentLogin.
  ///
  /// In en, this message translates to:
  /// **'For safety, sign out and in again, then set up two-step verification straight away.'**
  String get admMfaRecentLogin;

  /// No description provided for @admMfaNotEnabled.
  ///
  /// In en, this message translates to:
  /// **'Authenticator apps aren\'t switched on for this project yet. See \"Two-step verification\" in the README admin guide.'**
  String get admMfaNotEnabled;

  /// No description provided for @admCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get admCopy;

  /// No description provided for @admNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get admNotFoundTitle;

  /// No description provided for @admNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'This admin page doesn\'t exist. Pick one from the menu.'**
  String get admNotFoundMessage;

  /// No description provided for @admLast7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get admLast7Days;

  /// No description provided for @admLast30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get admLast30Days;

  /// No description provided for @admLast90Days.
  ///
  /// In en, this message translates to:
  /// **'Last 90 days'**
  String get admLast90Days;

  /// No description provided for @admCustomRange.
  ///
  /// In en, this message translates to:
  /// **'Custom range…'**
  String get admCustomRange;

  /// No description provided for @admUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get admUnknown;

  /// No description provided for @admDevicePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get admDevicePhone;

  /// No description provided for @admDeviceTablet.
  ///
  /// In en, this message translates to:
  /// **'Tablet'**
  String get admDeviceTablet;

  /// No description provided for @admDeviceComputer.
  ///
  /// In en, this message translates to:
  /// **'Computer'**
  String get admDeviceComputer;

  /// No description provided for @admUnisex.
  ///
  /// In en, this message translates to:
  /// **'Unisex'**
  String get admUnisex;

  /// No description provided for @admRefreshed.
  ///
  /// In en, this message translates to:
  /// **'Numbers updated'**
  String get admRefreshed;

  /// No description provided for @admVisitorsNow.
  ///
  /// In en, this message translates to:
  /// **'Visitors now'**
  String get admVisitorsNow;

  /// No description provided for @admVisitorsNowNote.
  ///
  /// In en, this message translates to:
  /// **'On the site in the last 5 minutes'**
  String get admVisitorsNowNote;

  /// No description provided for @admVisitorsTodayWeekMonth.
  ///
  /// In en, this message translates to:
  /// **'Visitors today'**
  String get admVisitorsTodayWeekMonth;

  /// No description provided for @admWeekMonth.
  ///
  /// In en, this message translates to:
  /// **'7 days: {week} · 30 days: {month}'**
  String admWeekMonth(String week, String month);

  /// No description provided for @admTotalUsers.
  ///
  /// In en, this message translates to:
  /// **'Registered users'**
  String get admTotalUsers;

  /// No description provided for @admNewThisWeek.
  ///
  /// In en, this message translates to:
  /// **'{count} new this week'**
  String admNewThisWeek(String count);

  /// No description provided for @admTotalProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get admTotalProducts;

  /// No description provided for @admOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get admOutOfStock;

  /// No description provided for @admBuyClicks.
  ///
  /// In en, this message translates to:
  /// **'“Buy on store” clicks today'**
  String get admBuyClicks;

  /// No description provided for @admLast7And30.
  ///
  /// In en, this message translates to:
  /// **'7 days: {week} · 30 days: {month}'**
  String admLast7And30(String week, String month);

  /// No description provided for @admEstimatedEarnings.
  ///
  /// In en, this message translates to:
  /// **'Estimated earnings'**
  String get admEstimatedEarnings;

  /// No description provided for @admForSelectedRange.
  ///
  /// In en, this message translates to:
  /// **'For the selected dates'**
  String get admForSelectedRange;

  /// No description provided for @admLastPriceSync.
  ///
  /// In en, this message translates to:
  /// **'Last price sync'**
  String get admLastPriceSync;

  /// No description provided for @admNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get admNever;

  /// No description provided for @admNoSyncErrors.
  ///
  /// In en, this message translates to:
  /// **'No errors'**
  String get admNoSyncErrors;

  /// No description provided for @admSyncErrorsIn.
  ///
  /// In en, this message translates to:
  /// **'Errors: {stores}'**
  String admSyncErrorsIn(String stores);

  /// No description provided for @admDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get admDate;

  /// No description provided for @admVisitors.
  ///
  /// In en, this message translates to:
  /// **'Visitors'**
  String get admVisitors;

  /// No description provided for @admSignups.
  ///
  /// In en, this message translates to:
  /// **'Sign-ups'**
  String get admSignups;

  /// No description provided for @admSearches.
  ///
  /// In en, this message translates to:
  /// **'Searches'**
  String get admSearches;

  /// No description provided for @admSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get admSummary;

  /// No description provided for @admMetric.
  ///
  /// In en, this message translates to:
  /// **'Metric'**
  String get admMetric;

  /// No description provided for @admValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get admValue;

  /// No description provided for @admClicksPerStore.
  ///
  /// In en, this message translates to:
  /// **'Clicks per store'**
  String get admClicksPerStore;

  /// No description provided for @admStore.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get admStore;

  /// No description provided for @admTopProducts.
  ///
  /// In en, this message translates to:
  /// **'Top 10 clicked products'**
  String get admTopProducts;

  /// No description provided for @admProduct.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get admProduct;

  /// No description provided for @admTopSearches.
  ///
  /// In en, this message translates to:
  /// **'Top searches'**
  String get admTopSearches;

  /// No description provided for @admSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get admSearch;

  /// No description provided for @admCount.
  ///
  /// In en, this message translates to:
  /// **'Count'**
  String get admCount;

  /// No description provided for @admDashboardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'How the shop is doing. Numbers update every 30 minutes.'**
  String get admDashboardSubtitle;

  /// No description provided for @admRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get admRefresh;

  /// No description provided for @admExport.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get admExport;

  /// No description provided for @admExportPdf.
  ///
  /// In en, this message translates to:
  /// **'Export PDF'**
  String get admExportPdf;

  /// No description provided for @admVisitorsAndSignups.
  ///
  /// In en, this message translates to:
  /// **'Visitors and sign-ups'**
  String get admVisitorsAndSignups;

  /// No description provided for @admNoDataYet.
  ///
  /// In en, this message translates to:
  /// **'No data for these dates yet.'**
  String get admNoDataYet;

  /// No description provided for @admTopCategories.
  ///
  /// In en, this message translates to:
  /// **'Top categories (by clicks)'**
  String get admTopCategories;

  /// No description provided for @admVisitsByCountry.
  ///
  /// In en, this message translates to:
  /// **'Visits by country'**
  String get admVisitsByCountry;

  /// No description provided for @admVisitsByDevice.
  ///
  /// In en, this message translates to:
  /// **'Visits by device'**
  String get admVisitsByDevice;

  /// No description provided for @admAttnSyncErrors.
  ///
  /// In en, this message translates to:
  /// **'Price sync failed for {stores}'**
  String admAttnSyncErrors(String stores);

  /// No description provided for @admAttnNoImages.
  ///
  /// In en, this message translates to:
  /// **'{count} products have no picture'**
  String admAttnNoImages(String count);

  /// No description provided for @admAttnNoTranslations.
  ///
  /// In en, this message translates to:
  /// **'{count} products are missing translations'**
  String admAttnNoTranslations(String count);

  /// No description provided for @admAttnBrokenLinks.
  ///
  /// In en, this message translates to:
  /// **'{count} store links look broken'**
  String admAttnBrokenLinks(String count);

  /// No description provided for @admAttnFeaturedOut.
  ///
  /// In en, this message translates to:
  /// **'{count} featured products are out of stock everywhere'**
  String admAttnFeaturedOut(String count);

  /// No description provided for @admAttnSupport.
  ///
  /// In en, this message translates to:
  /// **'{count} new support messages'**
  String admAttnSupport(String count);

  /// No description provided for @admNeedsAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get admNeedsAttention;

  /// No description provided for @admAllGood.
  ///
  /// In en, this message translates to:
  /// **'All good'**
  String get admAllGood;

  /// No description provided for @admNothingToFix.
  ///
  /// In en, this message translates to:
  /// **'Nothing needs fixing right now.'**
  String get admNothingToFix;

  /// No description provided for @admAddProduct.
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get admAddProduct;

  /// No description provided for @admApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get admApply;

  /// No description provided for @admBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get admBrand;

  /// No description provided for @admCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get admCategory;

  /// No description provided for @admDeleteDemo.
  ///
  /// In en, this message translates to:
  /// **'Delete demo products'**
  String get admDeleteDemo;

  /// No description provided for @admDeleteProductsTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {count} products?'**
  String admDeleteProductsTitle(int count);

  /// No description provided for @admDeleteProductsMessage.
  ///
  /// In en, this message translates to:
  /// **'They disappear from the shop at once. This can\'t be undone.'**
  String get admDeleteProductsMessage;

  /// No description provided for @admDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get admDeleted;

  /// No description provided for @admDemo.
  ///
  /// In en, this message translates to:
  /// **'Demo'**
  String get admDemo;

  /// No description provided for @admDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get admDraft;

  /// No description provided for @admDuplicateFinder.
  ///
  /// In en, this message translates to:
  /// **'Find duplicates'**
  String get admDuplicateFinder;

  /// No description provided for @admFeatured.
  ///
  /// In en, this message translates to:
  /// **'Featured'**
  String get admFeatured;

  /// No description provided for @admGender.
  ///
  /// In en, this message translates to:
  /// **'For'**
  String get admGender;

  /// No description provided for @admImage.
  ///
  /// In en, this message translates to:
  /// **'Picture'**
  String get admImage;

  /// No description provided for @admImportCsv.
  ///
  /// In en, this message translates to:
  /// **'Import CSV'**
  String get admImportCsv;

  /// No description provided for @admInStock.
  ///
  /// In en, this message translates to:
  /// **'In stock'**
  String get admInStock;

  /// No description provided for @admLinkChecker.
  ///
  /// In en, this message translates to:
  /// **'Check store links'**
  String get admLinkChecker;

  /// No description provided for @admLowestPrice.
  ///
  /// In en, this message translates to:
  /// **'Lowest price'**
  String get admLowestPrice;

  /// No description provided for @admMakeFeatured.
  ///
  /// In en, this message translates to:
  /// **'Feature'**
  String get admMakeFeatured;

  /// No description provided for @admMissingData.
  ///
  /// In en, this message translates to:
  /// **'Missing data'**
  String get admMissingData;

  /// No description provided for @admMissingImage.
  ///
  /// In en, this message translates to:
  /// **'No picture'**
  String get admMissingImage;

  /// No description provided for @admMissingPrice.
  ///
  /// In en, this message translates to:
  /// **'No price'**
  String get admMissingPrice;

  /// No description provided for @admMissingTranslation.
  ///
  /// In en, this message translates to:
  /// **'Missing translation'**
  String get admMissingTranslation;

  /// No description provided for @admMoreTools.
  ///
  /// In en, this message translates to:
  /// **'More tools'**
  String get admMoreTools;

  /// No description provided for @admName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get admName;

  /// No description provided for @admNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get admNo;

  /// No description provided for @admNoDemoProducts.
  ///
  /// In en, this message translates to:
  /// **'There are no demo products.'**
  String get admNoDemoProducts;

  /// No description provided for @admNoProductsMessage.
  ///
  /// In en, this message translates to:
  /// **'Add your first product, or import a spreadsheet.'**
  String get admNoProductsMessage;

  /// No description provided for @admNoProductsTitle.
  ///
  /// In en, this message translates to:
  /// **'No products yet'**
  String get admNoProductsTitle;

  /// No description provided for @admProductsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Everything in the catalogue, published and drafts.'**
  String get admProductsSubtitle;

  /// No description provided for @admPublish.
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get admPublish;

  /// No description provided for @admPublished.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get admPublished;

  /// No description provided for @admResultsFor.
  ///
  /// In en, this message translates to:
  /// **'Results for “{query}”'**
  String admResultsFor(String query);

  /// No description provided for @admSetCategory.
  ///
  /// In en, this message translates to:
  /// **'Set category'**
  String get admSetCategory;

  /// No description provided for @admStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get admStatus;

  /// No description provided for @admStock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get admStock;

  /// No description provided for @admStores.
  ///
  /// In en, this message translates to:
  /// **'Stores'**
  String get admStores;

  /// No description provided for @admSubcategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get admSubcategory;

  /// No description provided for @admUnfeature.
  ///
  /// In en, this message translates to:
  /// **'Unfeature'**
  String get admUnfeature;

  /// No description provided for @admUnpublish.
  ///
  /// In en, this message translates to:
  /// **'Unpublish'**
  String get admUnpublish;

  /// No description provided for @admUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get admUpdated;

  /// No description provided for @admYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get admYes;

  /// No description provided for @admAddPictureLink.
  ///
  /// In en, this message translates to:
  /// **'Add a picture link'**
  String get admAddPictureLink;

  /// No description provided for @admAffiliateLink.
  ///
  /// In en, this message translates to:
  /// **'Affiliate link'**
  String get admAffiliateLink;

  /// No description provided for @admBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get admBack;

  /// No description provided for @admBasics.
  ///
  /// In en, this message translates to:
  /// **'Basics'**
  String get admBasics;

  /// No description provided for @admCantPublishYet.
  ///
  /// In en, this message translates to:
  /// **'Not ready to publish'**
  String get admCantPublishYet;

  /// No description provided for @admClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get admClose;

  /// No description provided for @admColorHex.
  ///
  /// In en, this message translates to:
  /// **'Colour (hex)'**
  String get admColorHex;

  /// No description provided for @admDeleteProductTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this product?'**
  String get admDeleteProductTitle;

  /// No description provided for @admDemoHelp.
  ///
  /// In en, this message translates to:
  /// **'Sample product for testing. “Delete demo products” removes all of them at once.'**
  String get admDemoHelp;

  /// No description provided for @admDemoProduct.
  ///
  /// In en, this message translates to:
  /// **'Demo product'**
  String get admDemoProduct;

  /// No description provided for @admDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get admDescription;

  /// No description provided for @admDraftSaved.
  ///
  /// In en, this message translates to:
  /// **'Draft saved. Shoppers can\'t see it.'**
  String get admDraftSaved;

  /// No description provided for @admFeaturedHelp.
  ///
  /// In en, this message translates to:
  /// **'Shown in the home page\'s featured row.'**
  String get admFeaturedHelp;

  /// No description provided for @admGarmentType.
  ///
  /// In en, this message translates to:
  /// **'Garment type'**
  String get admGarmentType;

  /// No description provided for @admLastChecked.
  ///
  /// In en, this message translates to:
  /// **'Price last checked: {time}'**
  String admLastChecked(String time);

  /// No description provided for @admLayer.
  ///
  /// In en, this message translates to:
  /// **'Layer on the model'**
  String get admLayer;

  /// No description provided for @admLivePreview.
  ///
  /// In en, this message translates to:
  /// **'Live preview'**
  String get admLivePreview;

  /// No description provided for @admMainPicture.
  ///
  /// In en, this message translates to:
  /// **'Main'**
  String get admMainPicture;

  /// No description provided for @admMerchandising.
  ///
  /// In en, this message translates to:
  /// **'Merchandising'**
  String get admMerchandising;

  /// No description provided for @admMetaDescription.
  ///
  /// In en, this message translates to:
  /// **'Meta description'**
  String get admMetaDescription;

  /// No description provided for @admMetaTitle.
  ///
  /// In en, this message translates to:
  /// **'Meta title'**
  String get admMetaTitle;

  /// No description provided for @admModelPreview.
  ///
  /// In en, this message translates to:
  /// **'The model wearing this product'**
  String get admModelPreview;

  /// No description provided for @admNeedCategory.
  ///
  /// In en, this message translates to:
  /// **'Pick a category.'**
  String get admNeedCategory;

  /// No description provided for @admNeedLink.
  ///
  /// In en, this message translates to:
  /// **'Every store with a price needs its link.'**
  String get admNeedLink;

  /// No description provided for @admNeedName.
  ///
  /// In en, this message translates to:
  /// **'Give it a name.'**
  String get admNeedName;

  /// No description provided for @admNeedPrice.
  ///
  /// In en, this message translates to:
  /// **'Add a price from at least one store.'**
  String get admNeedPrice;

  /// No description provided for @admNewProduct.
  ///
  /// In en, this message translates to:
  /// **'New product'**
  String get admNewProduct;

  /// No description provided for @admNoPicturesYet.
  ///
  /// In en, this message translates to:
  /// **'No pictures yet.'**
  String get admNoPicturesYet;

  /// No description provided for @admNoPriceHistory.
  ///
  /// In en, this message translates to:
  /// **'Prices will be charted here after the first changes.'**
  String get admNoPriceHistory;

  /// No description provided for @admOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get admOk;

  /// No description provided for @admOldPriceTry.
  ///
  /// In en, this message translates to:
  /// **'Old price (₺)'**
  String get admOldPriceTry;

  /// No description provided for @admOutfitBuilder.
  ///
  /// In en, this message translates to:
  /// **'Outfit Builder'**
  String get admOutfitBuilder;

  /// No description provided for @admOutfitHelp.
  ///
  /// In en, this message translates to:
  /// **'How the drawn model wears this piece. Leave empty for things the model can\'t wear.'**
  String get admOutfitHelp;

  /// No description provided for @admPattern.
  ///
  /// In en, this message translates to:
  /// **'Pattern'**
  String get admPattern;

  /// No description provided for @admPictureLink.
  ///
  /// In en, this message translates to:
  /// **'Picture link'**
  String get admPictureLink;

  /// No description provided for @admPictures.
  ///
  /// In en, this message translates to:
  /// **'Pictures'**
  String get admPictures;

  /// No description provided for @admPicturesHelp.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder: the first picture is the main one. Uploads are turned into WebP automatically.'**
  String get admPicturesHelp;

  /// No description provided for @admPreviewNeeds.
  ///
  /// In en, this message translates to:
  /// **'The preview appears once it has a category and a price.'**
  String get admPreviewNeeds;

  /// No description provided for @admPreviewPage.
  ///
  /// In en, this message translates to:
  /// **'Preview product page'**
  String get admPreviewPage;

  /// No description provided for @admPriceHistory.
  ///
  /// In en, this message translates to:
  /// **'Price history'**
  String get admPriceHistory;

  /// No description provided for @admPriceTry.
  ///
  /// In en, this message translates to:
  /// **'Price (₺)'**
  String get admPriceTry;

  /// No description provided for @admProductNotFound.
  ///
  /// In en, this message translates to:
  /// **'This product doesn\'t exist any more.'**
  String get admProductNotFound;

  /// No description provided for @admPublishedToast.
  ///
  /// In en, this message translates to:
  /// **'Published. It\'s in the shop now.'**
  String get admPublishedToast;

  /// No description provided for @admRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get admRemove;

  /// No description provided for @admSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get admSaveChanges;

  /// No description provided for @admSaveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get admSaveDraft;

  /// No description provided for @admSeo.
  ///
  /// In en, this message translates to:
  /// **'SEO'**
  String get admSeo;

  /// No description provided for @admShowOnModel.
  ///
  /// In en, this message translates to:
  /// **'Show on the model'**
  String get admShowOnModel;

  /// No description provided for @admShowOnModelHelp.
  ///
  /// In en, this message translates to:
  /// **'Lets shoppers try it on in the Outfit Builder.'**
  String get admShowOnModelHelp;

  /// No description provided for @admSlug.
  ///
  /// In en, this message translates to:
  /// **'Address (slug)'**
  String get admSlug;

  /// No description provided for @admSlugHelp.
  ///
  /// In en, this message translates to:
  /// **'Lower-case words with dashes, for example black-linen-shirt.'**
  String get admSlugHelp;

  /// No description provided for @admSoldAt.
  ///
  /// In en, this message translates to:
  /// **'Sold at {store}'**
  String admSoldAt(String store);

  /// No description provided for @admStoreOffers.
  ///
  /// In en, this message translates to:
  /// **'Store offers'**
  String get admStoreOffers;

  /// No description provided for @admTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get admTags;

  /// No description provided for @admTagsHelp.
  ///
  /// In en, this message translates to:
  /// **'Separate with commas: summer, linen, office'**
  String get admTagsHelp;

  /// No description provided for @admTrending.
  ///
  /// In en, this message translates to:
  /// **'Trending'**
  String get admTrending;

  /// No description provided for @admTrendingScore.
  ///
  /// In en, this message translates to:
  /// **'Trending score'**
  String get admTrendingScore;

  /// No description provided for @admTrendingScoreHelp.
  ///
  /// In en, this message translates to:
  /// **'Higher shows first in trending lists.'**
  String get admTrendingScoreHelp;

  /// No description provided for @admUnsaved.
  ///
  /// In en, this message translates to:
  /// **'unsaved changes'**
  String get admUnsaved;

  /// No description provided for @admUploadPictures.
  ///
  /// In en, this message translates to:
  /// **'Upload pictures'**
  String get admUploadPictures;

  /// No description provided for @admUploaded.
  ///
  /// In en, this message translates to:
  /// **'Uploaded'**
  String get admUploaded;

  /// No description provided for @admImportNoName.
  ///
  /// In en, this message translates to:
  /// **'no name'**
  String get admImportNoName;

  /// No description provided for @admImportBadCategory.
  ///
  /// In en, this message translates to:
  /// **'unknown category “{value}”'**
  String admImportBadCategory(String value);

  /// No description provided for @admImportBadPrice.
  ///
  /// In en, this message translates to:
  /// **'{store} price “{value}” isn\'t a number'**
  String admImportBadPrice(String store, String value);

  /// No description provided for @admImportNoLink.
  ///
  /// In en, this message translates to:
  /// **'{store} has a price but no link'**
  String admImportNoLink(String store);

  /// No description provided for @admImportNoPrice.
  ///
  /// In en, this message translates to:
  /// **'no price from any store'**
  String get admImportNoPrice;

  /// No description provided for @admImportBadColour.
  ///
  /// In en, this message translates to:
  /// **'colour “{value}” isn\'t a hex code like #1E1E1E'**
  String admImportBadColour(String value);

  /// No description provided for @admImportDone.
  ///
  /// In en, this message translates to:
  /// **'Imported {written} products. Skipped {skipped} that already existed and {failed} rows with problems.'**
  String admImportDone(int written, int skipped, int failed);

  /// No description provided for @admRow.
  ///
  /// In en, this message translates to:
  /// **'Row'**
  String get admRow;

  /// No description provided for @admProblems.
  ///
  /// In en, this message translates to:
  /// **'Problems'**
  String get admProblems;

  /// No description provided for @admImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import products from CSV'**
  String get admImportTitle;

  /// No description provided for @admImportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add or update many products at once from a spreadsheet saved as CSV.'**
  String get admImportSubtitle;

  /// No description provided for @admImportStep1.
  ///
  /// In en, this message translates to:
  /// **'1. Choose the file'**
  String get admImportStep1;

  /// No description provided for @admChooseCsv.
  ///
  /// In en, this message translates to:
  /// **'Choose CSV file'**
  String get admChooseCsv;

  /// No description provided for @admImportFileRows.
  ///
  /// In en, this message translates to:
  /// **'{file}: {count} rows'**
  String admImportFileRows(String file, int count);

  /// No description provided for @admImportTemplateHint.
  ///
  /// In en, this message translates to:
  /// **'Start from tool/seed/products-template.csv to match every column automatically.'**
  String get admImportTemplateHint;

  /// No description provided for @admImportStep2.
  ///
  /// In en, this message translates to:
  /// **'2. Match the columns'**
  String get admImportStep2;

  /// No description provided for @admNotInFile.
  ///
  /// In en, this message translates to:
  /// **'not in the file'**
  String get admNotInFile;

  /// No description provided for @admImportStep3.
  ///
  /// In en, this message translates to:
  /// **'3. Check and import'**
  String get admImportStep3;

  /// No description provided for @admImportPublish.
  ///
  /// In en, this message translates to:
  /// **'Publish straight away'**
  String get admImportPublish;

  /// No description provided for @admImportPublishHelp.
  ///
  /// In en, this message translates to:
  /// **'Off: products arrive as drafts for you to check first.'**
  String get admImportPublishHelp;

  /// No description provided for @admImportOverwrite.
  ///
  /// In en, this message translates to:
  /// **'Update products that already exist'**
  String get admImportOverwrite;

  /// No description provided for @admImportOverwriteHelp.
  ///
  /// In en, this message translates to:
  /// **'Rows with the id of an existing product change it; off skips them.'**
  String get admImportOverwriteHelp;

  /// No description provided for @admReadyRows.
  ///
  /// In en, this message translates to:
  /// **'{count} ready'**
  String admReadyRows(int count);

  /// No description provided for @admProblemRows.
  ///
  /// In en, this message translates to:
  /// **'{count} with problems'**
  String admProblemRows(int count);

  /// No description provided for @admImportRows.
  ///
  /// In en, this message translates to:
  /// **'Import {count} products'**
  String admImportRows(int count);

  /// No description provided for @admDownloadErrorReport.
  ///
  /// In en, this message translates to:
  /// **'Download error report'**
  String get admDownloadErrorReport;

  /// No description provided for @admMergeTitle.
  ///
  /// In en, this message translates to:
  /// **'Merge these products?'**
  String get admMergeTitle;

  /// No description provided for @admMergeMessage.
  ///
  /// In en, this message translates to:
  /// **'“{name}” keeps its details and gets the store offers and pictures of the other {count}, which are then deleted.'**
  String admMergeMessage(String name, int count);

  /// No description provided for @admMerge.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get admMerge;

  /// No description provided for @admMerged.
  ///
  /// In en, this message translates to:
  /// **'Merged'**
  String get admMerged;

  /// No description provided for @admDuplicatesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The same product from different stores, listed twice. Keep one and its offers are combined.'**
  String get admDuplicatesSubtitle;

  /// No description provided for @admHowAlike.
  ///
  /// In en, this message translates to:
  /// **'How alike the names must be'**
  String get admHowAlike;

  /// No description provided for @admNoDuplicates.
  ///
  /// In en, this message translates to:
  /// **'No duplicates found'**
  String get admNoDuplicates;

  /// No description provided for @admNoDuplicatesMessage.
  ///
  /// In en, this message translates to:
  /// **'Lower the slider to look for less similar names.'**
  String get admNoDuplicatesMessage;

  /// No description provided for @admKeepThis.
  ///
  /// In en, this message translates to:
  /// **'Keep this one'**
  String get admKeepThis;

  /// No description provided for @admLinksChecked.
  ///
  /// In en, this message translates to:
  /// **'Checked {checked} links: {broken} broken, {blocked} blocked by the store.'**
  String admLinksChecked(int checked, int broken, int blocked);

  /// No description provided for @admLinkCheckerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Opens every “Buy on store” link from our server. “Blocked” means the store refused a robot, not that the link is wrong.'**
  String get admLinkCheckerSubtitle;

  /// No description provided for @admCheckAllLinks.
  ///
  /// In en, this message translates to:
  /// **'Check all links'**
  String get admCheckAllLinks;

  /// No description provided for @admNoLinkProblems.
  ///
  /// In en, this message translates to:
  /// **'No links here'**
  String get admNoLinkProblems;

  /// No description provided for @admNoLinkProblemsMessage.
  ///
  /// In en, this message translates to:
  /// **'Run a check, or pick another status.'**
  String get admNoLinkProblemsMessage;

  /// No description provided for @admLinkBroken.
  ///
  /// In en, this message translates to:
  /// **'Broken'**
  String get admLinkBroken;

  /// No description provided for @admLinkBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get admLinkBlocked;

  /// No description provided for @admLinkOk.
  ///
  /// In en, this message translates to:
  /// **'Works'**
  String get admLinkOk;

  /// No description provided for @admHttpCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get admHttpCode;

  /// No description provided for @admLink.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get admLink;

  /// No description provided for @admChecked.
  ///
  /// In en, this message translates to:
  /// **'Checked'**
  String get admChecked;

  /// No description provided for @admAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get admAdd;

  /// No description provided for @admDeleteItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this?'**
  String get admDeleteItemTitle;

  /// No description provided for @admDeleteItemMessage.
  ///
  /// In en, this message translates to:
  /// **'It disappears from the shop at once. This can\'t be undone.'**
  String get admDeleteItemMessage;

  /// No description provided for @admAddItem.
  ///
  /// In en, this message translates to:
  /// **'Add {item}'**
  String admAddItem(String item);

  /// No description provided for @admEditItem.
  ///
  /// In en, this message translates to:
  /// **'Edit {item}'**
  String admEditItem(String item);

  /// No description provided for @admSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get admSave;

  /// No description provided for @admUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get admUpload;

  /// No description provided for @admAny.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get admAny;

  /// No description provided for @admBrandsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Brands and their logos.'**
  String get admBrandsSubtitle;

  /// No description provided for @admByRules.
  ///
  /// In en, this message translates to:
  /// **'By rules'**
  String get admByRules;

  /// No description provided for @admCategoriesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Drag to change the order in the shop. Names change in all five languages at once.'**
  String get admCategoriesSubtitle;

  /// No description provided for @admCategoryNames.
  ///
  /// In en, this message translates to:
  /// **'Names in every language'**
  String get admCategoryNames;

  /// No description provided for @admChooseProducts.
  ///
  /// In en, this message translates to:
  /// **'Choose products'**
  String get admChooseProducts;

  /// No description provided for @admCollection.
  ///
  /// In en, this message translates to:
  /// **'collection'**
  String get admCollection;

  /// No description provided for @admCollectionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Product sets for the home page, chosen by hand or filled by rules.'**
  String get admCollectionsSubtitle;

  /// No description provided for @admDoneCount.
  ///
  /// In en, this message translates to:
  /// **'Done ({count})'**
  String admDoneCount(int count);

  /// No description provided for @admFeaturedOnly.
  ///
  /// In en, this message translates to:
  /// **'Featured products only'**
  String get admFeaturedOnly;

  /// No description provided for @admHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get admHidden;

  /// No description provided for @admHideInShop.
  ///
  /// In en, this message translates to:
  /// **'Hide in the shop'**
  String get admHideInShop;

  /// No description provided for @admIcon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get admIcon;

  /// No description provided for @admLogo.
  ///
  /// In en, this message translates to:
  /// **'Logo'**
  String get admLogo;

  /// No description provided for @admManual.
  ///
  /// In en, this message translates to:
  /// **'Chosen by hand'**
  String get admManual;

  /// No description provided for @admMaxPrice.
  ///
  /// In en, this message translates to:
  /// **'Highest price (₺)'**
  String get admMaxPrice;

  /// No description provided for @admMaxProducts.
  ///
  /// In en, this message translates to:
  /// **'Most products'**
  String get admMaxProducts;

  /// No description provided for @admMode.
  ///
  /// In en, this message translates to:
  /// **'How products are chosen'**
  String get admMode;

  /// No description provided for @admNeedTitle.
  ///
  /// In en, this message translates to:
  /// **'Give it a title.'**
  String get admNeedTitle;

  /// No description provided for @admNoProductsChosen.
  ///
  /// In en, this message translates to:
  /// **'No products chosen yet.'**
  String get admNoProductsChosen;

  /// No description provided for @admOnSaleOnly.
  ///
  /// In en, this message translates to:
  /// **'On sale only'**
  String get admOnSaleOnly;

  /// No description provided for @admOrder.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get admOrder;

  /// No description provided for @admProductMissing.
  ///
  /// In en, this message translates to:
  /// **'No longer in the catalogue'**
  String get admProductMissing;

  /// No description provided for @admRulesHelp.
  ///
  /// In en, this message translates to:
  /// **'Products matching all of these, cheapest first. The list updates each time you save.'**
  String get admRulesHelp;

  /// No description provided for @admShowInShop.
  ///
  /// In en, this message translates to:
  /// **'Show in the shop'**
  String get admShowInShop;

  /// No description provided for @admShowOnHome.
  ///
  /// In en, this message translates to:
  /// **'Show on the home page'**
  String get admShowOnHome;

  /// No description provided for @admShown.
  ///
  /// In en, this message translates to:
  /// **'Shown'**
  String get admShown;

  /// No description provided for @admSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Subtitle'**
  String get admSubtitle;

  /// No description provided for @admTag.
  ///
  /// In en, this message translates to:
  /// **'Tag'**
  String get admTag;

  /// No description provided for @admTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get admTitle;

  /// No description provided for @admWebsite.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get admWebsite;

  /// No description provided for @admAddBanner.
  ///
  /// In en, this message translates to:
  /// **'Add banner'**
  String get admAddBanner;

  /// No description provided for @admAddressSlug.
  ///
  /// In en, this message translates to:
  /// **'Web address'**
  String get admAddressSlug;

  /// No description provided for @admAddressSlugHelp.
  ///
  /// In en, this message translates to:
  /// **'Letters, numbers and dashes. The page opens at /c/ followed by this. It can\'t be changed later.'**
  String get admAddressSlugHelp;

  /// No description provided for @admAllLanguages.
  ///
  /// In en, this message translates to:
  /// **'All languages'**
  String get admAllLanguages;

  /// No description provided for @admBanner.
  ///
  /// In en, this message translates to:
  /// **'Banner'**
  String get admBanner;

  /// No description provided for @admBanners.
  ///
  /// In en, this message translates to:
  /// **'Banners'**
  String get admBanners;

  /// No description provided for @admCampaign.
  ///
  /// In en, this message translates to:
  /// **'campaign'**
  String get admCampaign;

  /// No description provided for @admCampaignNeeds.
  ///
  /// In en, this message translates to:
  /// **'Add a web address and an English title.'**
  String get admCampaignNeeds;

  /// No description provided for @admCampaignsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Landing pages with their own banner and products, shown between two dates.'**
  String get admCampaignsSubtitle;

  /// No description provided for @admCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get admCode;

  /// No description provided for @admConsentDate.
  ///
  /// In en, this message translates to:
  /// **'Agreed on'**
  String get admConsentDate;

  /// No description provided for @admCoupon.
  ///
  /// In en, this message translates to:
  /// **'coupon'**
  String get admCoupon;

  /// No description provided for @admCouponNeedsCode.
  ///
  /// In en, this message translates to:
  /// **'Add a code or a link.'**
  String get admCouponNeedsCode;

  /// No description provided for @admCouponShownHelp.
  ///
  /// In en, this message translates to:
  /// **'Expired coupons are hidden in the shop automatically.'**
  String get admCouponShownHelp;

  /// No description provided for @admCouponsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Discount codes and deals from the stores. They hide themselves after the end date.'**
  String get admCouponsSubtitle;

  /// No description provided for @admDefaultOutfit.
  ///
  /// In en, this message translates to:
  /// **'Outfit on the model'**
  String get admDefaultOutfit;

  /// No description provided for @admDefaultOutfitHelp.
  ///
  /// In en, this message translates to:
  /// **'What the model wears when someone opens the Outfit Builder for the first time. Pick one item per layer.'**
  String get admDefaultOutfitHelp;

  /// No description provided for @admDefaultOutfitHelpLabel.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get admDefaultOutfitHelpLabel;

  /// No description provided for @admDeleteSubscribersMessage.
  ///
  /// In en, this message translates to:
  /// **'Their sign-up and consent record will be removed permanently. To stop emails but keep the record, unsubscribe them instead.'**
  String get admDeleteSubscribersMessage;

  /// No description provided for @admDeleteSubscribersTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {count} subscribers?'**
  String admDeleteSubscribersTitle(int count);

  /// No description provided for @admDownloadSitemap.
  ///
  /// In en, this message translates to:
  /// **'Download sitemap.xml'**
  String get admDownloadSitemap;

  /// No description provided for @admDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get admDownloaded;

  /// No description provided for @admEmailOn.
  ///
  /// In en, this message translates to:
  /// **'Email messages on'**
  String get admEmailOn;

  /// No description provided for @admEmailOnHelp.
  ///
  /// In en, this message translates to:
  /// **'Needs the Trigger Email extension (see the Admin guide).'**
  String get admEmailOnHelp;

  /// No description provided for @admEnds.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get admEnds;

  /// No description provided for @admExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get admExpired;

  /// No description provided for @admExpires.
  ///
  /// In en, this message translates to:
  /// **'Expires'**
  String get admExpires;

  /// No description provided for @admFaq.
  ///
  /// In en, this message translates to:
  /// **'FAQ'**
  String get admFaq;

  /// No description provided for @admFeaturedProducts.
  ///
  /// In en, this message translates to:
  /// **'Featured products'**
  String get admFeaturedProducts;

  /// No description provided for @admFeaturedProductsHelp.
  ///
  /// In en, this message translates to:
  /// **'Shown in this order. If empty, products marked \"Featured\" are shown.'**
  String get admFeaturedProductsHelp;

  /// No description provided for @admHeroBody.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get admHeroBody;

  /// No description provided for @admHeroEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Small line above the title'**
  String get admHeroEyebrow;

  /// No description provided for @admHeroMobileTitle.
  ///
  /// In en, this message translates to:
  /// **'Title on phones'**
  String get admHeroMobileTitle;

  /// No description provided for @admHeroTexts.
  ///
  /// In en, this message translates to:
  /// **'Top of the page'**
  String get admHeroTexts;

  /// No description provided for @admHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get admHeroTitle;

  /// No description provided for @admHomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What visitors see first. Changes appear in the shop as soon as you save.'**
  String get admHomeSubtitle;

  /// No description provided for @admLanguages.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get admLanguages;

  /// No description provided for @admLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get admLive;

  /// No description provided for @admMaxPerDay.
  ///
  /// In en, this message translates to:
  /// **'Most messages per person per day'**
  String get admMaxPerDay;

  /// No description provided for @admMessageBody.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get admMessageBody;

  /// No description provided for @admMessageTitle.
  ///
  /// In en, this message translates to:
  /// **'Heading'**
  String get admMessageTitle;

  /// No description provided for @admMinDropPercent.
  ///
  /// In en, this message translates to:
  /// **'Smallest price drop to notify (%)'**
  String get admMinDropPercent;

  /// No description provided for @admMissingLangs.
  ///
  /// In en, this message translates to:
  /// **'Missing: {langs}'**
  String admMissingLangs(String langs);

  /// No description provided for @admNewLast30.
  ///
  /// In en, this message translates to:
  /// **'New in 30 days'**
  String get admNewLast30;

  /// No description provided for @admNewsletterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'People who signed up for emails, with the date they agreed.'**
  String get admNewsletterSubtitle;

  /// No description provided for @admNoBanners.
  ///
  /// In en, this message translates to:
  /// **'No banners yet.'**
  String get admNoBanners;

  /// No description provided for @admNoSubscribers.
  ///
  /// In en, this message translates to:
  /// **'No subscribers'**
  String get admNoSubscribers;

  /// No description provided for @admNoSubscribersHelp.
  ///
  /// In en, this message translates to:
  /// **'Sign-ups from the shop\'s newsletter form will appear here.'**
  String get admNoSubscribersHelp;

  /// No description provided for @admNoteBackInStock.
  ///
  /// In en, this message translates to:
  /// **'Back in stock'**
  String get admNoteBackInStock;

  /// No description provided for @admNotePriceDrop.
  ///
  /// In en, this message translates to:
  /// **'Price drop'**
  String get admNotePriceDrop;

  /// No description provided for @admNoteWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly deals email'**
  String get admNoteWeekly;

  /// No description provided for @admNoteWelcome.
  ///
  /// In en, this message translates to:
  /// **'Newsletter welcome'**
  String get admNoteWelcome;

  /// No description provided for @admNotificationsNotSent.
  ///
  /// In en, this message translates to:
  /// **'Sending messages is not switched on yet; these settings and texts are saved for when it is.'**
  String get admNotificationsNotSent;

  /// No description provided for @admNotificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'When the shop may send messages, and the text of each one.'**
  String get admNotificationsSubtitle;

  /// No description provided for @admPage.
  ///
  /// In en, this message translates to:
  /// **'Page'**
  String get admPage;

  /// No description provided for @admPageText.
  ///
  /// In en, this message translates to:
  /// **'Page text'**
  String get admPageText;

  /// No description provided for @admPageTextHelp.
  ///
  /// In en, this message translates to:
  /// **'Leave an empty line between paragraphs. A line starting with \"## \" becomes a heading; on the FAQ page, each heading is a question.'**
  String get admPageTextHelp;

  /// No description provided for @admPagesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'About, Contact, Privacy, Terms, Affiliate disclosure and FAQ. A published page replaces the built-in text.'**
  String get admPagesSubtitle;

  /// No description provided for @admPickPage.
  ///
  /// In en, this message translates to:
  /// **'Choose which page this is.'**
  String get admPickPage;

  /// No description provided for @admPublishedOnSite.
  ///
  /// In en, this message translates to:
  /// **'Show this text in the shop'**
  String get admPublishedOnSite;

  /// No description provided for @admPublishedOnSiteHelp.
  ///
  /// In en, this message translates to:
  /// **'Off: the shop keeps showing its built-in text.'**
  String get admPublishedOnSiteHelp;

  /// No description provided for @admPushOn.
  ///
  /// In en, this message translates to:
  /// **'Push notifications on'**
  String get admPushOn;

  /// No description provided for @admScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get admScheduled;

  /// No description provided for @admSectionBanners.
  ///
  /// In en, this message translates to:
  /// **'Banners'**
  String get admSectionBanners;

  /// No description provided for @admSectionCoupons.
  ///
  /// In en, this message translates to:
  /// **'Coupons and deals'**
  String get admSectionCoupons;

  /// No description provided for @admSectionFeatured.
  ///
  /// In en, this message translates to:
  /// **'Featured'**
  String get admSectionFeatured;

  /// No description provided for @admSectionForYou.
  ///
  /// In en, this message translates to:
  /// **'Picked for you'**
  String get admSectionForYou;

  /// No description provided for @admSectionOrder.
  ///
  /// In en, this message translates to:
  /// **'Sections and their order'**
  String get admSectionOrder;

  /// No description provided for @admSectionTrending.
  ///
  /// In en, this message translates to:
  /// **'Trending'**
  String get admSectionTrending;

  /// No description provided for @admSendingRules.
  ///
  /// In en, this message translates to:
  /// **'Sending rules'**
  String get admSendingRules;

  /// No description provided for @admSeoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'How the shop appears in search results and when a link is shared.'**
  String get admSeoSubtitle;

  /// No description provided for @admShareImage.
  ///
  /// In en, this message translates to:
  /// **'Share picture'**
  String get admShareImage;

  /// No description provided for @admShareImageHelp.
  ///
  /// In en, this message translates to:
  /// **'Shown when a link to the shop is shared. Best size: 1200 × 630.'**
  String get admShareImageHelp;

  /// No description provided for @admSiteAddress.
  ///
  /// In en, this message translates to:
  /// **'Shop address'**
  String get admSiteAddress;

  /// No description provided for @admSiteDescription.
  ///
  /// In en, this message translates to:
  /// **'Description in search results'**
  String get admSiteDescription;

  /// No description provided for @admSiteTitle.
  ///
  /// In en, this message translates to:
  /// **'Title in search results'**
  String get admSiteTitle;

  /// No description provided for @admSitemap.
  ///
  /// In en, this message translates to:
  /// **'Sitemap'**
  String get admSitemap;

  /// No description provided for @admSitemapHelp.
  ///
  /// In en, this message translates to:
  /// **'A list of all shop pages for search engines. Download it and put it in the web folder, or submit it in Google Search Console.'**
  String get admSitemapHelp;

  /// No description provided for @admSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get admSource;

  /// No description provided for @admStarts.
  ///
  /// In en, this message translates to:
  /// **'Starts'**
  String get admStarts;

  /// No description provided for @admSubscribed.
  ///
  /// In en, this message translates to:
  /// **'Subscribed'**
  String get admSubscribed;

  /// No description provided for @admSubscribers.
  ///
  /// In en, this message translates to:
  /// **'Subscribers'**
  String get admSubscribers;

  /// No description provided for @admTemplatePlaceholders.
  ///
  /// In en, this message translates to:
  /// **'You can use these in messages; they are filled in when sending:'**
  String get admTemplatePlaceholders;

  /// No description provided for @admUnsubscribe.
  ///
  /// In en, this message translates to:
  /// **'Unsubscribe'**
  String get admUnsubscribe;

  /// No description provided for @admUnsubscribed.
  ///
  /// In en, this message translates to:
  /// **'Unsubscribed'**
  String get admUnsubscribed;

  /// No description provided for @admApiKeys.
  ///
  /// In en, this message translates to:
  /// **'Store API keys'**
  String get admApiKeys;

  /// No description provided for @admApiKeysAfter.
  ///
  /// In en, this message translates to:
  /// **'After setting or changing a key, deploy the functions again so they use it:'**
  String get admApiKeysAfter;

  /// No description provided for @admApiKeysHelp.
  ///
  /// In en, this message translates to:
  /// **'For safety, API keys are never shown or saved in this panel. They are kept in Firebase\'s secret storage and only the price-update functions can read them. To set one, run the command below in a terminal in the project folder, then paste the key when it asks.'**
  String get admApiKeysHelp;

  /// No description provided for @admAverageOrder.
  ///
  /// In en, this message translates to:
  /// **'Average order (₺)'**
  String get admAverageOrder;

  /// No description provided for @admClicksPerDay.
  ///
  /// In en, this message translates to:
  /// **'Clicks to the stores per day'**
  String get admClicksPerDay;

  /// No description provided for @admClicksToStores.
  ///
  /// In en, this message translates to:
  /// **'Clicks to stores'**
  String get admClicksToStores;

  /// No description provided for @admCommission.
  ///
  /// In en, this message translates to:
  /// **'Commission'**
  String get admCommission;

  /// No description provided for @admCommissionRate.
  ///
  /// In en, this message translates to:
  /// **'Commission rate (0.05 = 5%)'**
  String get admCommissionRate;

  /// No description provided for @admConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get admConnected;

  /// No description provided for @admConversionRate.
  ///
  /// In en, this message translates to:
  /// **'Share of clicks that buy (0.02 = 2%)'**
  String get admConversionRate;

  /// No description provided for @admCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get admCopied;

  /// No description provided for @admDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get admDuration;

  /// No description provided for @admEarningsPerClick.
  ///
  /// In en, this message translates to:
  /// **'Earnings per click'**
  String get admEarningsPerClick;

  /// No description provided for @admEarningsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What the store links earn. The estimate comes from clicks; the reported numbers come from the stores\' partner reports you import.'**
  String get admEarningsSubtitle;

  /// No description provided for @admEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get admEdit;

  /// No description provided for @admErrors.
  ///
  /// In en, this message translates to:
  /// **'Errors'**
  String get admErrors;

  /// No description provided for @admEstimateNumbers.
  ///
  /// In en, this message translates to:
  /// **'Numbers for the estimate'**
  String get admEstimateNumbers;

  /// No description provided for @admEstimateNumbersHelp.
  ///
  /// In en, this message translates to:
  /// **'Used only to estimate earnings from clicks. Adjust them when real reports come in.'**
  String get admEstimateNumbersHelp;

  /// No description provided for @admEstimateSummary.
  ///
  /// In en, this message translates to:
  /// **'{conversion} of clicks buy · average order {order} · commission {commission}'**
  String admEstimateSummary(String conversion, String order, String commission);

  /// No description provided for @admEstimatedByStore.
  ///
  /// In en, this message translates to:
  /// **'Estimated earnings by store'**
  String get admEstimatedByStore;

  /// No description provided for @admEstimatedNote.
  ///
  /// In en, this message translates to:
  /// **'Estimate from clicks'**
  String get admEstimatedNote;

  /// No description provided for @admFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get admFailed;

  /// No description provided for @admImportFormatHelp.
  ///
  /// In en, this message translates to:
  /// **'Import a CSV from the store\'s partner panel with the columns date, store, orders, sales and commission (Turkish column names also work). Importing the same day and store again replaces it.'**
  String get admImportFormatHelp;

  /// No description provided for @admImportNothing.
  ///
  /// In en, this message translates to:
  /// **'No usable rows found. Check that the file has date, store and commission columns.'**
  String get admImportNothing;

  /// No description provided for @admImportReport.
  ///
  /// In en, this message translates to:
  /// **'Import report'**
  String get admImportReport;

  /// No description provided for @admImportRowsMessage.
  ///
  /// In en, this message translates to:
  /// **'Each row is saved as that store\'s earnings for that day.'**
  String get admImportRowsMessage;

  /// No description provided for @admImportRowsTitle.
  ///
  /// In en, this message translates to:
  /// **'Import {count} rows?'**
  String admImportRowsTitle(int count);

  /// No description provided for @admImportSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count} rows will be skipped because the date, store or commission is missing.'**
  String admImportSkipped(int count);

  /// No description provided for @admImported.
  ///
  /// In en, this message translates to:
  /// **'{count} rows imported'**
  String admImported(int count);

  /// No description provided for @admLastSync.
  ///
  /// In en, this message translates to:
  /// **'Last sync'**
  String get admLastSync;

  /// No description provided for @admLastSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'Last sync failed'**
  String get admLastSyncFailed;

  /// No description provided for @admNoReportsHelp.
  ///
  /// In en, this message translates to:
  /// **'Import a commission report from the store\'s partner panel to see real earnings here.'**
  String get admNoReportsHelp;

  /// No description provided for @admNoReportsYet.
  ///
  /// In en, this message translates to:
  /// **'No reports yet'**
  String get admNoReportsYet;

  /// No description provided for @admNoSyncs.
  ///
  /// In en, this message translates to:
  /// **'No syncs yet'**
  String get admNoSyncs;

  /// No description provided for @admNoSyncsHelp.
  ///
  /// In en, this message translates to:
  /// **'Price updates run on a schedule; each run will be listed here.'**
  String get admNoSyncsHelp;

  /// No description provided for @admNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get admNotConnected;

  /// No description provided for @admNotConnectedHelp.
  ///
  /// In en, this message translates to:
  /// **'Prices from this store aren\'t updated automatically yet. Its connection needs the store\'s API keys (see below) and partner approval.'**
  String get admNotConnectedHelp;

  /// No description provided for @admNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get admNotSet;

  /// No description provided for @admOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get admOrders;

  /// No description provided for @admOrdersCount.
  ///
  /// In en, this message translates to:
  /// **'{count} orders'**
  String admOrdersCount(int count);

  /// No description provided for @admReportedEarnings.
  ///
  /// In en, this message translates to:
  /// **'Reported earnings'**
  String get admReportedEarnings;

  /// No description provided for @admReportedEntries.
  ///
  /// In en, this message translates to:
  /// **'Imported reports'**
  String get admReportedEntries;

  /// No description provided for @admResult.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get admResult;

  /// No description provided for @admRetry.
  ///
  /// In en, this message translates to:
  /// **'Run again'**
  String get admRetry;

  /// No description provided for @admSales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get admSales;

  /// No description provided for @admSeconds.
  ///
  /// In en, this message translates to:
  /// **'{value} s'**
  String admSeconds(String value);

  /// No description provided for @admStoresSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The stores OnePress links to: connection, price updates and tracking.'**
  String get admStoresSubtitle;

  /// No description provided for @admSucceeded.
  ///
  /// In en, this message translates to:
  /// **'Succeeded'**
  String get admSucceeded;

  /// No description provided for @admSyncAll.
  ///
  /// In en, this message translates to:
  /// **'Sync all stores'**
  String get admSyncAll;

  /// No description provided for @admSyncDone.
  ///
  /// In en, this message translates to:
  /// **'Prices updated'**
  String get admSyncDone;

  /// No description provided for @admSyncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get admSyncNow;

  /// No description provided for @admSyncSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Every price update, scheduled or started by hand.'**
  String get admSyncSubtitle;

  /// No description provided for @admTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get admTime;

  /// No description provided for @admTrackingCode.
  ///
  /// In en, this message translates to:
  /// **'Tracking code'**
  String get admTrackingCode;

  /// No description provided for @admTrackingCodeHelp.
  ///
  /// In en, this message translates to:
  /// **'Added to the end of every link to this store, so purchases are credited to OnePress. Write it exactly as it\'s added, for example &tag=yourname-21. Not a secret. Only owners can change it.'**
  String get admTrackingCodeHelp;

  /// No description provided for @admTrigger.
  ///
  /// In en, this message translates to:
  /// **'Started by'**
  String get admTrigger;

  /// No description provided for @admTriggerManual.
  ///
  /// In en, this message translates to:
  /// **'By hand'**
  String get admTriggerManual;

  /// No description provided for @admTriggerSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get admTriggerSchedule;

  /// No description provided for @admAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get admAccount;

  /// No description provided for @admActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get admActive;

  /// No description provided for @admActiveThisWeek.
  ///
  /// In en, this message translates to:
  /// **'Signed in this week'**
  String get admActiveThisWeek;

  /// No description provided for @admAddNote.
  ///
  /// In en, this message translates to:
  /// **'Add note'**
  String get admAddNote;

  /// No description provided for @admAddNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Only the team sees this note.'**
  String get admAddNoteHint;

  /// No description provided for @admAdminPanel.
  ///
  /// In en, this message translates to:
  /// **'Admin panel'**
  String get admAdminPanel;

  /// No description provided for @admCantChangeOwnRole.
  ///
  /// In en, this message translates to:
  /// **'You can\'t change your own role. Ask another owner.'**
  String get admCantChangeOwnRole;

  /// No description provided for @admCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get admCountry;

  /// No description provided for @admDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get admDeleteAccount;

  /// No description provided for @admDeleteAccountMessage.
  ///
  /// In en, this message translates to:
  /// **'The account, saved items, outfits and profile are deleted for good. Export the data first if they asked for a copy. This can\'t be undone.'**
  String get admDeleteAccountMessage;

  /// No description provided for @admDeleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this account?'**
  String get admDeleteAccountTitle;

  /// No description provided for @admDevice.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get admDevice;

  /// No description provided for @admDisableAccount.
  ///
  /// In en, this message translates to:
  /// **'Disable account'**
  String get admDisableAccount;

  /// No description provided for @admDisableMessage.
  ///
  /// In en, this message translates to:
  /// **'They are signed out everywhere and can\'t sign in until the account is enabled again. Nothing is deleted.'**
  String get admDisableMessage;

  /// No description provided for @admDisableTitle.
  ///
  /// In en, this message translates to:
  /// **'Disable this account?'**
  String get admDisableTitle;

  /// No description provided for @admDisabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get admDisabled;

  /// No description provided for @admEmailNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Email not verified'**
  String get admEmailNotVerified;

  /// No description provided for @admEmailVerified.
  ///
  /// In en, this message translates to:
  /// **'Email verified'**
  String get admEmailVerified;

  /// No description provided for @admEnableAccount.
  ///
  /// In en, this message translates to:
  /// **'Enable account'**
  String get admEnableAccount;

  /// No description provided for @admExportData.
  ///
  /// In en, this message translates to:
  /// **'Export data (KVKK)'**
  String get admExportData;

  /// No description provided for @admFailedSignIns.
  ///
  /// In en, this message translates to:
  /// **'Failed sign-ins ({count} today)'**
  String admFailedSignIns(int count);

  /// No description provided for @admFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favourites'**
  String get admFavorites;

  /// No description provided for @admInvite.
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get admInvite;

  /// No description provided for @admInviteAdmin.
  ///
  /// In en, this message translates to:
  /// **'Invite an admin'**
  String get admInviteAdmin;

  /// No description provided for @admInviteHelp.
  ///
  /// In en, this message translates to:
  /// **'If the person has no account yet, one is created without a password. You get a link to pass on so they choose their own password; nobody else ever sees it. Owners and managers must set up two-step sign-in.'**
  String get admInviteHelp;

  /// No description provided for @admInviteLinkHelp.
  ///
  /// In en, this message translates to:
  /// **'Send this link to {email} yourself (for example by email). It lets them choose a password and works once. They can also use \"Forgot password\" on the sign-in page.'**
  String admInviteLinkHelp(String email);

  /// No description provided for @admInviteLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Link to choose a password'**
  String get admInviteLinkTitle;

  /// No description provided for @admInvited.
  ///
  /// In en, this message translates to:
  /// **'Invited'**
  String get admInvited;

  /// No description provided for @admInvitedOn.
  ///
  /// In en, this message translates to:
  /// **'Invited on'**
  String get admInvitedOn;

  /// No description provided for @admJoined.
  ///
  /// In en, this message translates to:
  /// **'Joined'**
  String get admJoined;

  /// No description provided for @admLastSignIn.
  ///
  /// In en, this message translates to:
  /// **'Last sign-in'**
  String get admLastSignIn;

  /// No description provided for @admLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get admLoadMore;

  /// No description provided for @admLoginsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Who signed in, from what kind of device and country. After 5 failed admin sign-ins in 15 minutes the account is locked for 15 minutes.'**
  String get admLoginsSubtitle;

  /// No description provided for @admMfaRule.
  ///
  /// In en, this message translates to:
  /// **'Owners and managers must sign in with a code from an authenticator app (two-step sign-in).'**
  String get admMfaRule;

  /// No description provided for @admNeverSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Not signed in yet'**
  String get admNeverSignedIn;

  /// No description provided for @admNoFailures.
  ///
  /// In en, this message translates to:
  /// **'No failed sign-ins'**
  String get admNoFailures;

  /// No description provided for @admNoFailuresHelp.
  ///
  /// In en, this message translates to:
  /// **'Failed admin sign-ins will be listed here.'**
  String get admNoFailuresHelp;

  /// No description provided for @admNoSignIns.
  ///
  /// In en, this message translates to:
  /// **'No sign-ins yet'**
  String get admNoSignIns;

  /// No description provided for @admNoSignInsHelp.
  ///
  /// In en, this message translates to:
  /// **'Sign-ins to the shop and to this panel will be listed here.'**
  String get admNoSignInsHelp;

  /// No description provided for @admNoUsers.
  ///
  /// In en, this message translates to:
  /// **'No accounts'**
  String get admNoUsers;

  /// No description provided for @admNoUsersHelp.
  ///
  /// In en, this message translates to:
  /// **'Accounts created in the shop will appear here.'**
  String get admNoUsersHelp;

  /// No description provided for @admNotSubscribed.
  ///
  /// In en, this message translates to:
  /// **'Not subscribed'**
  String get admNotSubscribed;

  /// No description provided for @admPasswordResetMessage.
  ///
  /// In en, this message translates to:
  /// **'Firebase will email {email} a link to choose a new password. You never see or set their password.'**
  String admPasswordResetMessage(String email);

  /// No description provided for @admPasswordResetSent.
  ///
  /// In en, this message translates to:
  /// **'Password reset email sent'**
  String get admPasswordResetSent;

  /// No description provided for @admProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get admProfile;

  /// No description provided for @admReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get admReason;

  /// No description provided for @admRecentSignIns.
  ///
  /// In en, this message translates to:
  /// **'Recent sign-ins'**
  String get admRecentSignIns;

  /// No description provided for @admRemoveFromTeam.
  ///
  /// In en, this message translates to:
  /// **'Remove from team'**
  String get admRemoveFromTeam;

  /// No description provided for @admRemoveFromTeamMessage.
  ///
  /// In en, this message translates to:
  /// **'They lose access to the admin panel right away. Their shop account stays.'**
  String get admRemoveFromTeamMessage;

  /// No description provided for @admRemoveFromTeamTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove from the team?'**
  String get admRemoveFromTeamTitle;

  /// No description provided for @admRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get admRemoved;

  /// No description provided for @admRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get admRole;

  /// No description provided for @admRoleEditorHelp.
  ///
  /// In en, this message translates to:
  /// **'Products, categories, content, marketing and translations.'**
  String get admRoleEditorHelp;

  /// No description provided for @admRoleManagerHelp.
  ///
  /// In en, this message translates to:
  /// **'Everything except the admin team and settings.'**
  String get admRoleManagerHelp;

  /// No description provided for @admRoleOwnerHelp.
  ///
  /// In en, this message translates to:
  /// **'Everything, including the admin team, settings and backups.'**
  String get admRoleOwnerHelp;

  /// No description provided for @admRoleSupportHelp.
  ///
  /// In en, this message translates to:
  /// **'Support messages; can look at users and sign-ins but not change them.'**
  String get admRoleSupportHelp;

  /// No description provided for @admRoleViewerHelp.
  ///
  /// In en, this message translates to:
  /// **'Can look at everything allowed, change nothing.'**
  String get admRoleViewerHelp;

  /// No description provided for @admRolesExplained.
  ///
  /// In en, this message translates to:
  /// **'What each role can do'**
  String get admRolesExplained;

  /// No description provided for @admSavedItems.
  ///
  /// In en, this message translates to:
  /// **'Saved items'**
  String get admSavedItems;

  /// No description provided for @admSavedLooks.
  ///
  /// In en, this message translates to:
  /// **'Saved outfits'**
  String get admSavedLooks;

  /// No description provided for @admSendPasswordReset.
  ///
  /// In en, this message translates to:
  /// **'Send password reset'**
  String get admSendPasswordReset;

  /// No description provided for @admShop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get admShop;

  /// No description provided for @admSignInMethod.
  ///
  /// In en, this message translates to:
  /// **'Signs in with'**
  String get admSignInMethod;

  /// No description provided for @admSignIns.
  ///
  /// In en, this message translates to:
  /// **'Sign-ins'**
  String get admSignIns;

  /// No description provided for @admTeamMembers.
  ///
  /// In en, this message translates to:
  /// **'Team members'**
  String get admTeamMembers;

  /// No description provided for @admTeamNotes.
  ///
  /// In en, this message translates to:
  /// **'Team notes'**
  String get admTeamNotes;

  /// No description provided for @admTeamNotesHelp.
  ///
  /// In en, this message translates to:
  /// **'Private notes about this shopper, for example from a support conversation. The shopper never sees them.'**
  String get admTeamNotesHelp;

  /// No description provided for @admTeamSubtitle.
  ///
  /// In en, this message translates to:
  /// **'People who can open this panel and what they may do.'**
  String get admTeamSubtitle;

  /// No description provided for @admUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get admUnlock;

  /// No description provided for @admUnlockAccount.
  ///
  /// In en, this message translates to:
  /// **'Unlock an account'**
  String get admUnlockAccount;

  /// No description provided for @admUnlockHelp.
  ///
  /// In en, this message translates to:
  /// **'Type the email of the locked account. Locks also end by themselves after 15 minutes.'**
  String get admUnlockHelp;

  /// No description provided for @admUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Unlocked'**
  String get admUnlocked;

  /// No description provided for @admUserId.
  ///
  /// In en, this message translates to:
  /// **'User ID'**
  String get admUserId;

  /// No description provided for @admUsersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shop accounts. Open one to see details, disable it, reset the password or export its data.'**
  String get admUsersSubtitle;

  /// No description provided for @admUsersTotal.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get admUsersTotal;

  /// No description provided for @admWhere.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get admWhere;

  /// No description provided for @admYou.
  ///
  /// In en, this message translates to:
  /// **'you'**
  String get admYou;

  /// No description provided for @admNewInSevenDays.
  ///
  /// In en, this message translates to:
  /// **'New in 7 days'**
  String get admNewInSevenDays;

  /// No description provided for @admAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get admAll;

  /// No description provided for @admAssignedTo.
  ///
  /// In en, this message translates to:
  /// **'Assigned to'**
  String get admAssignedTo;

  /// No description provided for @admAssignedToMe.
  ///
  /// In en, this message translates to:
  /// **'Assigned to me'**
  String get admAssignedToMe;

  /// No description provided for @admHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get admHistory;

  /// No description provided for @admHistoryAssigned.
  ///
  /// In en, this message translates to:
  /// **'assigned'**
  String get admHistoryAssigned;

  /// No description provided for @admHistoryReplied.
  ///
  /// In en, this message translates to:
  /// **'opened a reply'**
  String get admHistoryReplied;

  /// No description provided for @admHistoryStatus.
  ///
  /// In en, this message translates to:
  /// **'status: {status}'**
  String admHistoryStatus(String status);

  /// No description provided for @admMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark as done'**
  String get admMarkDone;

  /// No description provided for @admNoMessages.
  ///
  /// In en, this message translates to:
  /// **'No messages'**
  String get admNoMessages;

  /// No description provided for @admNoMessagesHelp.
  ///
  /// In en, this message translates to:
  /// **'Messages sent with the shop\'s contact form appear here.'**
  String get admNoMessagesHelp;

  /// No description provided for @admNoSubject.
  ///
  /// In en, this message translates to:
  /// **'(no subject)'**
  String get admNoSubject;

  /// No description provided for @admNotDone.
  ///
  /// In en, this message translates to:
  /// **'Not done'**
  String get admNotDone;

  /// No description provided for @admPickMessage.
  ///
  /// In en, this message translates to:
  /// **'Choose a message'**
  String get admPickMessage;

  /// No description provided for @admPickMessageHelp.
  ///
  /// In en, this message translates to:
  /// **'Pick a message on the left to read and answer it.'**
  String get admPickMessageHelp;

  /// No description provided for @admReplyByEmail.
  ///
  /// In en, this message translates to:
  /// **'Reply by email'**
  String get admReplyByEmail;

  /// No description provided for @admReplyHelp.
  ///
  /// In en, this message translates to:
  /// **'Opens your email app with the address filled in. Your reply is sent from your own mailbox.'**
  String get admReplyHelp;

  /// No description provided for @admSearchMessages.
  ///
  /// In en, this message translates to:
  /// **'Search messages'**
  String get admSearchMessages;

  /// No description provided for @admSignedInShopper.
  ///
  /// In en, this message translates to:
  /// **'signed-in shopper'**
  String get admSignedInShopper;

  /// No description provided for @admStatusDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get admStatusDone;

  /// No description provided for @admStatusNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get admStatusNew;

  /// No description provided for @admStatusOpen.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get admStatusOpen;

  /// No description provided for @admSupportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Messages from the contact form. The shop has no reviews, so there\'s nothing to moderate.'**
  String get admSupportSubtitle;

  /// No description provided for @admBuiltInText.
  ///
  /// In en, this message translates to:
  /// **'Built-in: {text}'**
  String admBuiltInText(String text);

  /// No description provided for @admChanged.
  ///
  /// In en, this message translates to:
  /// **'Changed'**
  String get admChanged;

  /// No description provided for @admChangedTexts.
  ///
  /// In en, this message translates to:
  /// **'Changed texts'**
  String get admChangedTexts;

  /// No description provided for @admImportNoChanges.
  ///
  /// In en, this message translates to:
  /// **'The file has no changes compared with the current texts.'**
  String get admImportNoChanges;

  /// No description provided for @admImportTextsMessage.
  ///
  /// In en, this message translates to:
  /// **'The changed texts go live in the shop right away.'**
  String get admImportTextsMessage;

  /// No description provided for @admImportTextsTitle.
  ///
  /// In en, this message translates to:
  /// **'Change {count} texts?'**
  String admImportTextsTitle(int count);

  /// No description provided for @admKeepPlaceholders.
  ///
  /// In en, this message translates to:
  /// **'Keep these words exactly, with their brackets; they are filled in by the shop: {list}'**
  String admKeepPlaceholders(String list);

  /// No description provided for @admKey.
  ///
  /// In en, this message translates to:
  /// **'Text key'**
  String get admKey;

  /// No description provided for @admMissingLabel.
  ///
  /// In en, this message translates to:
  /// **'Missing'**
  String get admMissingLabel;

  /// No description provided for @admMissingTexts.
  ///
  /// In en, this message translates to:
  /// **'Missing translations'**
  String get admMissingTexts;

  /// No description provided for @admPlaceholderMissing.
  ///
  /// In en, this message translates to:
  /// **'Not saved: a placeholder is missing in {langs}.'**
  String admPlaceholderMissing(String langs);

  /// No description provided for @admResetToBuiltIn.
  ///
  /// In en, this message translates to:
  /// **'Reset to built-in'**
  String get admResetToBuiltIn;

  /// No description provided for @admShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get admShow;

  /// No description provided for @admTextReadOnly.
  ///
  /// In en, this message translates to:
  /// **'This text changes with a number (plural forms), so it can only be changed in the app\'s code.'**
  String get admTextReadOnly;

  /// No description provided for @admTexts.
  ///
  /// In en, this message translates to:
  /// **'Texts'**
  String get admTexts;

  /// No description provided for @admTranslationsCsvHelp.
  ///
  /// In en, this message translates to:
  /// **'Export CSV gives one row per text with the columns key, en, tr, ar, fr, so. Edit it (for example in a spreadsheet), then use Import CSV; only changed cells are saved.'**
  String get admTranslationsCsvHelp;

  /// No description provided for @admTranslationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Every text in the shop in five languages. Saved changes appear in the shop right away, without a new release.'**
  String get admTranslationsSubtitle;

  /// No description provided for @admAfter.
  ///
  /// In en, this message translates to:
  /// **'After'**
  String get admAfter;

  /// No description provided for @admArea.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get admArea;

  /// No description provided for @admAuditSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Every change made in this panel: who, what, before and after, when and from which country. Nobody can edit or delete these entries.'**
  String get admAuditSubtitle;

  /// No description provided for @admBackupBucket.
  ///
  /// In en, this message translates to:
  /// **'Backup storage bucket'**
  String get admBackupBucket;

  /// No description provided for @admBackupBucketHelp.
  ///
  /// In en, this message translates to:
  /// **'A Cloud Storage bucket in the same project. Leave empty to use the default name shown.'**
  String get admBackupBucketHelp;

  /// No description provided for @admBackupNow.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get admBackupNow;

  /// No description provided for @admBackupStarted.
  ///
  /// In en, this message translates to:
  /// **'Backup started. It takes a few minutes.'**
  String get admBackupStarted;

  /// No description provided for @admBackups.
  ///
  /// In en, this message translates to:
  /// **'Backups'**
  String get admBackups;

  /// No description provided for @admBackupsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The backup bucket {bucket} can\'t be read yet. Create it first (see the Admin guide).'**
  String admBackupsUnavailable(String bucket);

  /// No description provided for @admBefore.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get admBefore;

  /// No description provided for @admChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get admChange;

  /// No description provided for @admChangedFields.
  ///
  /// In en, this message translates to:
  /// **'Changed: {fields}'**
  String admChangedFields(String fields);

  /// No description provided for @admCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get admCheck;

  /// No description provided for @admConsoleFirestore.
  ///
  /// In en, this message translates to:
  /// **'Database usage'**
  String get admConsoleFirestore;

  /// No description provided for @admConsoleFunctions.
  ///
  /// In en, this message translates to:
  /// **'Function logs'**
  String get admConsoleFunctions;

  /// No description provided for @admConsoleUsage.
  ///
  /// In en, this message translates to:
  /// **'Usage and billing'**
  String get admConsoleUsage;

  /// No description provided for @admContactEmail.
  ///
  /// In en, this message translates to:
  /// **'Contact email'**
  String get admContactEmail;

  /// No description provided for @admCookieBannerOn.
  ///
  /// In en, this message translates to:
  /// **'Show the cookie notice'**
  String get admCookieBannerOn;

  /// No description provided for @admCookieBannerText.
  ///
  /// In en, this message translates to:
  /// **'Cookie notice text'**
  String get admCookieBannerText;

  /// No description provided for @admCookiesKvkk.
  ///
  /// In en, this message translates to:
  /// **'Cookies and KVKK'**
  String get admCookiesKvkk;

  /// No description provided for @admCreated.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get admCreated;

  /// No description provided for @admCurrencyNote.
  ///
  /// In en, this message translates to:
  /// **'Prices are shown in Turkish lira (₺, TRY), formatted for each visitor\'s language.'**
  String get admCurrencyNote;

  /// No description provided for @admDailyBackups.
  ///
  /// In en, this message translates to:
  /// **'Daily backups'**
  String get admDailyBackups;

  /// No description provided for @admDailyBackupsHelp.
  ///
  /// In en, this message translates to:
  /// **'Every night the whole database is copied to the backup bucket.'**
  String get admDailyBackupsHelp;

  /// No description provided for @admDeletedKind.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get admDeletedKind;

  /// No description provided for @admEmailAndBackups.
  ///
  /// In en, this message translates to:
  /// **'Weekly email and backups'**
  String get admEmailAndBackups;

  /// No description provided for @admFavicon.
  ///
  /// In en, this message translates to:
  /// **'Browser tab icon'**
  String get admFavicon;

  /// No description provided for @admGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get admGeneral;

  /// No description provided for @admHealthBackup.
  ///
  /// In en, this message translates to:
  /// **'Newest backup'**
  String get admHealthBackup;

  /// No description provided for @admHealthMissing.
  ///
  /// In en, this message translates to:
  /// **'none yet'**
  String get admHealthMissing;

  /// No description provided for @admHealthStats.
  ///
  /// In en, this message translates to:
  /// **'Daily statistics (yesterday)'**
  String get admHealthStats;

  /// No description provided for @admHealthSync.
  ///
  /// In en, this message translates to:
  /// **'Latest price update'**
  String get admHealthSync;

  /// No description provided for @admInstagram.
  ///
  /// In en, this message translates to:
  /// **'Instagram link'**
  String get admInstagram;

  /// No description provided for @admItem.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get admItem;

  /// No description provided for @admKvkkHelp.
  ///
  /// In en, this message translates to:
  /// **'Shown on the Privacy page and next to sign-up and newsletter forms. Have a lawyer check it.'**
  String get admKvkkHelp;

  /// No description provided for @admKvkkText.
  ///
  /// In en, this message translates to:
  /// **'KVKK notice (aydınlatma metni)'**
  String get admKvkkText;

  /// No description provided for @admMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Maintenance mode'**
  String get admMaintenance;

  /// No description provided for @admMaintenanceHelp.
  ///
  /// In en, this message translates to:
  /// **'Visitors see only the message below. The admin panel keeps working.'**
  String get admMaintenanceHelp;

  /// No description provided for @admMaintenanceMessage.
  ///
  /// In en, this message translates to:
  /// **'Message during maintenance'**
  String get admMaintenanceMessage;

  /// No description provided for @admMaintenanceOn.
  ///
  /// In en, this message translates to:
  /// **'Shop under maintenance'**
  String get admMaintenanceOn;

  /// No description provided for @admNoAudit.
  ///
  /// In en, this message translates to:
  /// **'No changes yet'**
  String get admNoAudit;

  /// No description provided for @admNoAuditHelp.
  ///
  /// In en, this message translates to:
  /// **'Changes made in the admin panel will be listed here.'**
  String get admNoAuditHelp;

  /// No description provided for @admNoBackups.
  ///
  /// In en, this message translates to:
  /// **'No backups yet.'**
  String get admNoBackups;

  /// No description provided for @admRestoreHelp.
  ///
  /// In en, this message translates to:
  /// **'Restoring overwrites the current data with the backup, so do it only when needed. In a terminal with the Google Cloud CLI, run the command below with the backup\'s address from the list.'**
  String get admRestoreHelp;

  /// No description provided for @admRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'How to restore a backup'**
  String get admRestoreTitle;

  /// No description provided for @admSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shop-wide settings. Only owners can change them.'**
  String get admSettingsSubtitle;

  /// No description provided for @admSiteName.
  ///
  /// In en, this message translates to:
  /// **'Shop name'**
  String get admSiteName;

  /// No description provided for @admSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get admSystem;

  /// No description provided for @admSystemHealth.
  ///
  /// In en, this message translates to:
  /// **'System health'**
  String get admSystemHealth;

  /// No description provided for @admTagline.
  ///
  /// In en, this message translates to:
  /// **'Short description'**
  String get admTagline;

  /// No description provided for @admWeeklyEmail.
  ///
  /// In en, this message translates to:
  /// **'Weekly summary email'**
  String get admWeeklyEmail;

  /// No description provided for @admWeeklyEmailHelp.
  ///
  /// In en, this message translates to:
  /// **'Every Monday: visitors, clicks, estimated earnings and new sign-ups. Needs the Trigger Email extension.'**
  String get admWeeklyEmailHelp;

  /// No description provided for @admWeeklyEmailTo.
  ///
  /// In en, this message translates to:
  /// **'Send it to'**
  String get admWeeklyEmailTo;

  /// No description provided for @admWho.
  ///
  /// In en, this message translates to:
  /// **'Who'**
  String get admWho;

  /// No description provided for @admCatalogSnapshot.
  ///
  /// In en, this message translates to:
  /// **'Catalogue on the last day'**
  String get admCatalogSnapshot;

  /// No description provided for @admClickCountries.
  ///
  /// In en, this message translates to:
  /// **'Clicks by country'**
  String get admClickCountries;

  /// No description provided for @admClicksAndEarnings.
  ///
  /// In en, this message translates to:
  /// **'Clicks and estimated earnings per day'**
  String get admClicksAndEarnings;

  /// No description provided for @admClicksByCategory.
  ///
  /// In en, this message translates to:
  /// **'Clicks by category'**
  String get admClicksByCategory;

  /// No description provided for @admClicksByStore.
  ///
  /// In en, this message translates to:
  /// **'Clicks by store'**
  String get admClicksByStore;

  /// No description provided for @admCountries.
  ///
  /// In en, this message translates to:
  /// **'Countries'**
  String get admCountries;

  /// No description provided for @admDevices.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get admDevices;

  /// No description provided for @admMeasure.
  ///
  /// In en, this message translates to:
  /// **'Measure'**
  String get admMeasure;

  /// No description provided for @admMostClickedProducts.
  ///
  /// In en, this message translates to:
  /// **'Most clicked products'**
  String get admMostClickedProducts;

  /// No description provided for @admNoResultSearches.
  ///
  /// In en, this message translates to:
  /// **'Searches with no results'**
  String get admNoResultSearches;

  /// No description provided for @admProductsPerStore.
  ///
  /// In en, this message translates to:
  /// **'Products per store'**
  String get admProductsPerStore;

  /// No description provided for @admReportClicks.
  ///
  /// In en, this message translates to:
  /// **'Clicks and earnings'**
  String get admReportClicks;

  /// No description provided for @admReportTraffic.
  ///
  /// In en, this message translates to:
  /// **'Traffic'**
  String get admReportTraffic;

  /// No description provided for @admReportsNote.
  ///
  /// In en, this message translates to:
  /// **'Reports use the daily totals, calculated every night (Istanbul time) and when you press Refresh on the dashboard. Guests are counted without personal data.'**
  String get admReportsNote;

  /// No description provided for @admReportsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a report and a period, then export it as CSV or PDF.'**
  String get admReportsSubtitle;

  /// No description provided for @admSearchTerm.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get admSearchTerm;

  /// No description provided for @admSearchesPerDay.
  ///
  /// In en, this message translates to:
  /// **'Searches per day'**
  String get admSearchesPerDay;

  /// No description provided for @admSignupsPerDay.
  ///
  /// In en, this message translates to:
  /// **'Sign-ups per day'**
  String get admSignupsPerDay;

  /// No description provided for @admVisitorsPerDay.
  ///
  /// In en, this message translates to:
  /// **'Visitors per day'**
  String get admVisitorsPerDay;

  /// No description provided for @admSkipSignIn.
  ///
  /// In en, this message translates to:
  /// **'Skip sign-in'**
  String get admSkipSignIn;

  /// Under the Skip sign-in button, shown only in the local admin preview (tool/admin_preview.dart).
  ///
  /// In en, this message translates to:
  /// **'Preview on this computer only, with sample data. The live website always asks you to sign in.'**
  String get admSkipSignInNote;

  /// No description provided for @admImportProducts.
  ///
  /// In en, this message translates to:
  /// **'Import products'**
  String get admImportProducts;

  /// No description provided for @admImportProductsDone.
  ///
  /// In en, this message translates to:
  /// **'New AliExpress products added'**
  String get admImportProductsDone;

  /// No description provided for @admImportProductsHelp.
  ///
  /// In en, this message translates to:
  /// **'Adds AliExpress best sellers for Kenya, Djibouti, Somalia and Ethiopia, priced in US dollars, and refreshes prices. Runs by itself every night on GitHub; this button opens it there, where “Run workflow” starts it now. Products already in the shop keep your edits.'**
  String get admImportProductsHelp;

  /// No description provided for @admLoginResetNeedEmail.
  ///
  /// In en, this message translates to:
  /// **'Type your email above first, then press “Forgot password?”.'**
  String get admLoginResetNeedEmail;

  /// No description provided for @admLoginResetSent.
  ///
  /// In en, this message translates to:
  /// **'If {email} has an admin account, we’ve emailed it a link to choose a password. Check the inbox and the spam folder.'**
  String admLoginResetSent(String email);

  /// No description provided for @admLoginCreate.
  ///
  /// In en, this message translates to:
  /// **'Create an admin account'**
  String get admLoginCreate;

  /// No description provided for @admLoginCreateIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose the email and password you will sign in with. An owner must give the account access before it can enter the admin.'**
  String get admLoginCreateIntro;

  /// No description provided for @admLoginConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Repeat password'**
  String get admLoginConfirmPassword;

  /// No description provided for @admLoginCreateButton.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get admLoginCreateButton;

  /// No description provided for @admLoginBackToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get admLoginBackToSignIn;

  /// No description provided for @admLoginPasswordShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters for the password.'**
  String get admLoginPasswordShort;

  /// No description provided for @admLoginPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'The two passwords are not the same.'**
  String get admLoginPasswordMismatch;

  /// No description provided for @admLoginEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'This email already has an account. Go back to sign in and press “Forgot password?” to choose a password for it.'**
  String get admLoginEmailInUse;

  /// No description provided for @admLoginEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get admLoginEmailInvalid;

  /// No description provided for @admLoginNotAdminHint.
  ///
  /// In en, this message translates to:
  /// **'An owner has to give this account access. After that, sign out and sign in again.'**
  String get admLoginNotAdminHint;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get navSearch;

  /// No description provided for @navOutfit.
  ///
  /// In en, this message translates to:
  /// **'Outfit'**
  String get navOutfit;

  /// No description provided for @navSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get navSaved;

  /// No description provided for @navAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get navAccount;

  /// No description provided for @navOutfitBuilder.
  ///
  /// In en, this message translates to:
  /// **'Outfit Builder'**
  String get navOutfitBuilder;

  /// No description provided for @navMainNavigation.
  ///
  /// In en, this message translates to:
  /// **'Main navigation'**
  String get navMainNavigation;

  /// No description provided for @navAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get navAll;

  /// No description provided for @navSubcategorySemantic.
  ///
  /// In en, this message translates to:
  /// **'{section}: {subcategory}'**
  String navSubcategorySemantic(String section, String subcategory);

  /// No description provided for @navHomeLink.
  ///
  /// In en, this message translates to:
  /// **'OnePress home'**
  String get navHomeLink;

  /// No description provided for @navCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get navCompare;

  /// No description provided for @navAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get navAbout;

  /// No description provided for @navContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get navContact;

  /// No description provided for @navAffiliateDisclosure.
  ///
  /// In en, this message translates to:
  /// **'Affiliate disclosure'**
  String get navAffiliateDisclosure;

  /// No description provided for @navPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get navPrivacyPolicy;

  /// No description provided for @navTermsOfUse.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get navTermsOfUse;

  /// No description provided for @navFooterTagline.
  ///
  /// In en, this message translates to:
  /// **'Shopping in one press. Search Amazon.com.tr, Trendyol and Shein at once, dress the model and buy the whole look.'**
  String get navFooterTagline;

  /// No description provided for @navFooterShop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get navFooterShop;

  /// No description provided for @navFooterTools.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get navFooterTools;

  /// No description provided for @navFooterStores.
  ///
  /// In en, this message translates to:
  /// **'Stores'**
  String get navFooterStores;

  /// No description provided for @navFooterCompany.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get navFooterCompany;

  /// No description provided for @navFooterCommission.
  ///
  /// In en, this message translates to:
  /// **'OnePress may earn a commission when you buy through links on this site. {amazonDisclosure}'**
  String navFooterCommission(String amazonDisclosure);

  /// No description provided for @titleHome.
  ///
  /// In en, this message translates to:
  /// **'OnePress | Compare Amazon.com.tr, Trendyol and Shein'**
  String get titleHome;

  /// No description provided for @titleProduct.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get titleProduct;

  /// No description provided for @titleQuery.
  ///
  /// In en, this message translates to:
  /// **'“{query}”'**
  String titleQuery(String query);

  /// No description provided for @titleSubcategoryInCategory.
  ///
  /// In en, this message translates to:
  /// **'{subcategory} · {category}'**
  String titleSubcategoryInCategory(String subcategory, String category);

  /// No description provided for @titleShopCategory.
  ///
  /// In en, this message translates to:
  /// **'Shop {category}'**
  String titleShopCategory(String category);

  /// No description provided for @titleLogIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get titleLogIn;

  /// No description provided for @titleComparePrices.
  ///
  /// In en, this message translates to:
  /// **'Compare prices'**
  String get titleComparePrices;

  /// No description provided for @titleDesignSystem.
  ///
  /// In en, this message translates to:
  /// **'Design system'**
  String get titleDesignSystem;

  /// No description provided for @titleNotFound.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get titleNotFound;

  /// No description provided for @homePriceDrops.
  ///
  /// In en, this message translates to:
  /// **'Price drops'**
  String get homePriceDrops;

  /// No description provided for @homePriceDropsNew.
  ///
  /// In en, this message translates to:
  /// **'Price drops, {count} new'**
  String homePriceDropsNew(int count);

  /// No description provided for @homeTrendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Trending now'**
  String get homeTrendingTitle;

  /// No description provided for @homeTrendingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What people are buying this week'**
  String get homeTrendingSubtitle;

  /// No description provided for @homeTrendingInCategory.
  ///
  /// In en, this message translates to:
  /// **'Trending in {category}'**
  String homeTrendingInCategory(String category);

  /// No description provided for @homeSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get homeSeeAll;

  /// No description provided for @homeNothingTrending.
  ///
  /// In en, this message translates to:
  /// **'Nothing trending in {category} yet.'**
  String homeNothingTrending(String category);

  /// No description provided for @homeNothingTrendingYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing trending yet.'**
  String get homeNothingTrendingYet;

  /// No description provided for @homeForYouTitle.
  ///
  /// In en, this message translates to:
  /// **'For you'**
  String get homeForYouTitle;

  /// No description provided for @homeForYouSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Picked from all three stores'**
  String get homeForYouSubtitle;

  /// No description provided for @homeMoreInCategory.
  ///
  /// In en, this message translates to:
  /// **'More in {category}'**
  String homeMoreInCategory(String category);

  /// No description provided for @homeLookPieces.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} piece} other{{count} pieces}}'**
  String homeLookPieces(int count);

  /// No description provided for @homeLookStores.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} store} other{{count} stores}}'**
  String homeLookStores(int count);

  /// No description provided for @homeHeroEyebrow.
  ///
  /// In en, this message translates to:
  /// **'The Outfit Builder'**
  String get homeHeroEyebrow;

  /// No description provided for @homeHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Your whole look, one press away.'**
  String get homeHeroTitle;

  /// No description provided for @homeHeroBody.
  ///
  /// In en, this message translates to:
  /// **'Search Amazon.com.tr, Trendyol and Shein at once. Tap clothes to dress the model, then buy every piece from the store that has it cheapest.'**
  String get homeHeroBody;

  /// No description provided for @homeDressTheModel.
  ///
  /// In en, this message translates to:
  /// **'Dress the model'**
  String get homeDressTheModel;

  /// No description provided for @homeBrowseTrending.
  ///
  /// In en, this message translates to:
  /// **'Browse trending'**
  String get homeBrowseTrending;

  /// No description provided for @homePricesFrom.
  ///
  /// In en, this message translates to:
  /// **'Prices from'**
  String get homePricesFrom;

  /// No description provided for @homeBuyTheLook.
  ///
  /// In en, this message translates to:
  /// **'Buy the look'**
  String get homeBuyTheLook;

  /// No description provided for @homeBuyTheLookSemantic.
  ///
  /// In en, this message translates to:
  /// **'Buy the look, {summary}, {price}'**
  String homeBuyTheLookSemantic(String summary, String price);

  /// No description provided for @homeOnTheModel.
  ///
  /// In en, this message translates to:
  /// **'On the model'**
  String get homeOnTheModel;

  /// No description provided for @homeTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get homeTotal;

  /// No description provided for @homeMobileHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Dress the model. Buy the whole look.'**
  String get homeMobileHeroTitle;

  /// No description provided for @homeTryIt.
  ///
  /// In en, this message translates to:
  /// **'Try it'**
  String get homeTryIt;

  /// No description provided for @homeCollectionSemantic.
  ///
  /// In en, this message translates to:
  /// **'{title} collection. {subtitle}'**
  String homeCollectionSemantic(String title, String subtitle);

  /// No description provided for @homeShopTheEdit.
  ///
  /// In en, this message translates to:
  /// **'Shop the edit'**
  String get homeShopTheEdit;

  /// No description provided for @homeNoPriceDrops.
  ///
  /// In en, this message translates to:
  /// **'No price drops right now.'**
  String get homeNoPriceDrops;

  /// No description provided for @homePriceDropSemantic.
  ///
  /// In en, this message translates to:
  /// **'{product}, now {price}, was {oldPrice}'**
  String homePriceDropSemantic(String product, String price, String oldPrice);

  /// No description provided for @searchAllOf.
  ///
  /// In en, this message translates to:
  /// **'All {name}'**
  String searchAllOf(String name);

  /// No description provided for @searchBestSellersIn.
  ///
  /// In en, this message translates to:
  /// **'Best sellers in {place}'**
  String searchBestSellersIn(String place);

  /// No description provided for @searchBestSellersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What shoppers buy most across all three stores'**
  String get searchBestSellersSubtitle;

  /// No description provided for @searchPlaceSubcategory.
  ///
  /// In en, this message translates to:
  /// **'{category} {subcategory}'**
  String searchPlaceSubcategory(String category, String subcategory);

  /// No description provided for @searchTitleQuery.
  ///
  /// In en, this message translates to:
  /// **'“{query}”'**
  String searchTitleQuery(String query);

  /// No description provided for @searchTitleQueryIn.
  ///
  /// In en, this message translates to:
  /// **'“{query}” in {place}'**
  String searchTitleQueryIn(String query, String place);

  /// No description provided for @searchTitleAll.
  ///
  /// In en, this message translates to:
  /// **'Search all three stores'**
  String get searchTitleAll;

  /// No description provided for @searchSearching.
  ///
  /// In en, this message translates to:
  /// **'Searching Amazon.com.tr, Trendyol and Shein…'**
  String get searchSearching;

  /// No description provided for @searchSummaryBrowse.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} product} other{{count} products}} from Amazon.com.tr, Trendyol and Shein, trending first.'**
  String searchSummaryBrowse(int count);

  /// No description provided for @searchSummaryBrowseIn.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} product} other{{count} products}} in {place} from Amazon.com.tr, Trendyol and Shein, trending first.'**
  String searchSummaryBrowseIn(int count, String place);

  /// No description provided for @searchSummaryResults.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} result} other{{count} results}} across Amazon.com.tr, Trendyol and Shein.'**
  String searchSummaryResults(int count);

  /// No description provided for @searchSummaryResultsIn.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} result} other{{count} results}} in {place} across Amazon.com.tr, Trendyol and Shein.'**
  String searchSummaryResultsIn(int count, String place);

  /// No description provided for @searchEyebrowShop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get searchEyebrowShop;

  /// No description provided for @searchRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get searchRecent;

  /// No description provided for @searchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get searchClear;

  /// No description provided for @searchClearRecent.
  ///
  /// In en, this message translates to:
  /// **'Clear recent searches'**
  String get searchClearRecent;

  /// No description provided for @searchAgain.
  ///
  /// In en, this message translates to:
  /// **'Search {query} again'**
  String searchAgain(String query);

  /// No description provided for @searchPopular.
  ///
  /// In en, this message translates to:
  /// **'Popular searches'**
  String get searchPopular;

  /// No description provided for @searchCategoryChip.
  ///
  /// In en, this message translates to:
  /// **'Category {name}'**
  String searchCategoryChip(String name);

  /// No description provided for @searchSubcategoryChip.
  ///
  /// In en, this message translates to:
  /// **'Subcategory {name}'**
  String searchSubcategoryChip(String name);

  /// No description provided for @searchStoreChip.
  ///
  /// In en, this message translates to:
  /// **'Store {name}'**
  String searchStoreChip(String name);

  /// No description provided for @searchOnSale.
  ///
  /// In en, this message translates to:
  /// **'On sale'**
  String get searchOnSale;

  /// No description provided for @searchFilters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get searchFilters;

  /// No description provided for @searchFiltersCount.
  ///
  /// In en, this message translates to:
  /// **'Filters ({count})'**
  String searchFiltersCount(int count);

  /// No description provided for @searchClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get searchClearAll;

  /// No description provided for @searchNoMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches those filters'**
  String get searchNoMatchTitle;

  /// No description provided for @searchNoResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'No results for “{query}”'**
  String searchNoResultsTitle(String query);

  /// No description provided for @searchNoMatchMessage.
  ///
  /// In en, this message translates to:
  /// **'Try removing a filter to see more from all three stores.'**
  String get searchNoMatchMessage;

  /// No description provided for @searchNoResultsMessage.
  ///
  /// In en, this message translates to:
  /// **'Check the spelling, or try a broader word like “shirt” or “bag”.'**
  String get searchNoResultsMessage;

  /// No description provided for @searchClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get searchClearFilters;

  /// No description provided for @searchBrowseEverything.
  ///
  /// In en, this message translates to:
  /// **'Browse everything'**
  String get searchBrowseEverything;

  /// No description provided for @searchSortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get searchSortBy;

  /// No description provided for @searchFilterCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get searchFilterCategory;

  /// No description provided for @searchFilterDeals.
  ///
  /// In en, this message translates to:
  /// **'Deals'**
  String get searchFilterDeals;

  /// No description provided for @searchFilterOnSale.
  ///
  /// In en, this message translates to:
  /// **'On sale or price dropped'**
  String get searchFilterOnSale;

  /// No description provided for @searchOptionResults.
  ///
  /// In en, this message translates to:
  /// **'{label}, {count, plural, =1{{count} result} other{{count} results}}'**
  String searchOptionResults(String label, int count);

  /// No description provided for @searchNoResultsButton.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get searchNoResultsButton;

  /// No description provided for @searchShowResults.
  ///
  /// In en, this message translates to:
  /// **'Show {count, plural, =1{{count} result} other{{count} results}}'**
  String searchShowResults(int count);

  /// No description provided for @searchSort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get searchSort;

  /// No description provided for @searchSortValue.
  ///
  /// In en, this message translates to:
  /// **'Sort: {sort}'**
  String searchSortValue(String sort);

  /// No description provided for @searchSortBySemantic.
  ///
  /// In en, this message translates to:
  /// **'Sort by, {sort}'**
  String searchSortBySemantic(String sort);

  /// A popular-search chip. Tapping it searches the English catalogue word.
  ///
  /// In en, this message translates to:
  /// **'Jeans'**
  String get searchTermJeans;

  /// A popular-search chip. Tapping it searches the English catalogue word.
  ///
  /// In en, this message translates to:
  /// **'Dresses'**
  String get searchTermDresses;

  /// A popular-search chip. Tapping it searches the English catalogue word.
  ///
  /// In en, this message translates to:
  /// **'Sneakers'**
  String get searchTermSneakers;

  /// A popular-search chip. Tapping it searches the English catalogue word.
  ///
  /// In en, this message translates to:
  /// **'Overshirt'**
  String get searchTermOvershirt;

  /// A popular-search chip. Tapping it searches the English catalogue word.
  ///
  /// In en, this message translates to:
  /// **'Earbuds'**
  String get searchTermEarbuds;

  /// A popular-search chip. Tapping it searches the English catalogue word.
  ///
  /// In en, this message translates to:
  /// **'Air fryer'**
  String get searchTermAirFryer;

  /// No description provided for @searchLoadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load products'**
  String get searchLoadErrorTitle;

  /// No description provided for @searchLoadErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get searchLoadErrorMessage;

  /// No description provided for @searchShowMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get searchShowMore;

  /// No description provided for @searchLoadMoreError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load more products.'**
  String get searchLoadMoreError;

  /// No description provided for @searchShowingOf.
  ///
  /// In en, this message translates to:
  /// **'Showing {shown} of {total}'**
  String searchShowingOf(int shown, int total);

  /// No description provided for @searchFilterGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get searchFilterGender;

  /// Above a policy; date is already formatted for the language, e.g. 26 November 2026.
  ///
  /// In en, this message translates to:
  /// **'Last updated {date}'**
  String infoLastUpdated(String date);

  /// No description provided for @infoBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get infoBack;

  /// No description provided for @infoAboutEyebrow.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get infoAboutEyebrow;

  /// No description provided for @infoAboutTitle.
  ///
  /// In en, this message translates to:
  /// **'Shopping in one press'**
  String get infoAboutTitle;

  /// No description provided for @infoAboutIntro.
  ///
  /// In en, this message translates to:
  /// **'OnePress puts Amazon.com.tr, Trendyol and Shein in one search, so you can compare prices in Turkish lira and build a whole outfit without opening three apps.'**
  String get infoAboutIntro;

  /// No description provided for @infoAboutWhatHeading.
  ///
  /// In en, this message translates to:
  /// **'What we do'**
  String get infoAboutWhatHeading;

  /// No description provided for @infoAboutWhatBody.
  ///
  /// In en, this message translates to:
  /// **'Search once and see matching products from all three stores side by side. Dress the model in the Outfit Builder to see how pieces go together, then buy each one from the store that sells it.'**
  String get infoAboutWhatBody;

  /// No description provided for @infoAboutNotHeading.
  ///
  /// In en, this message translates to:
  /// **'What we don’t do'**
  String get infoAboutNotHeading;

  /// No description provided for @infoAboutNotBody.
  ///
  /// In en, this message translates to:
  /// **'OnePress is not a shop. We don’t take payments, hold stock or ship orders. When you buy, you check out on the store’s own site, and that store handles payment, delivery and returns.'**
  String get infoAboutNotBody;

  /// No description provided for @infoAboutPaidHeading.
  ///
  /// In en, this message translates to:
  /// **'How we’re paid'**
  String get infoAboutPaidHeading;

  /// No description provided for @infoAboutPaidBody.
  ///
  /// In en, this message translates to:
  /// **'Some links to stores are affiliate links. If you buy after following one, the store may pay us a small commission. It never changes the price you pay, and it never decides which store we show first.'**
  String get infoAboutPaidBody;

  /// No description provided for @infoAboutTurkeyHeading.
  ///
  /// In en, this message translates to:
  /// **'Based in Turkey'**
  String get infoAboutTurkeyHeading;

  /// No description provided for @infoAboutTurkeyBody.
  ///
  /// In en, this message translates to:
  /// **'OnePress is based in Turkey and searches each store’s site for Turkey. Prices are shown in Turkish lira (₺).'**
  String get infoAboutTurkeyBody;

  /// No description provided for @infoAboutFounderHeading.
  ///
  /// In en, this message translates to:
  /// **'One founder, one press'**
  String get infoAboutFounderHeading;

  /// No description provided for @infoAboutFounderBody1.
  ///
  /// In en, this message translates to:
  /// **'OnePress is the work of Saad, our founder and CEO: a young entrepreneur with a computer engineering degree and a simple idea. Shopping should take one press, not ten tabs.'**
  String get infoAboutFounderBody1;

  /// No description provided for @infoAboutFounderBody2.
  ///
  /// In en, this message translates to:
  /// **'He doesn’t just run the company, he codes it. As a full-stack developer, Saad builds both sides of OnePress: the backend that keeps every product and price fresh behind the scenes, and the frontend you’re pressing right now.'**
  String get infoAboutFounderBody2;

  /// No description provided for @infoContactEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get infoContactEyebrow;

  /// No description provided for @infoContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Get in touch'**
  String get infoContactTitle;

  /// Contact page intro. 'Within two working days' is how quickly we aim to answer emails.
  ///
  /// In en, this message translates to:
  /// **'Questions, feedback or a partnership idea? Email us and a person will reply within two working days.'**
  String get infoContactIntro;

  /// No description provided for @infoContactOrderHeading.
  ///
  /// In en, this message translates to:
  /// **'About an order'**
  String get infoContactOrderHeading;

  /// No description provided for @infoContactOrderBody.
  ///
  /// In en, this message translates to:
  /// **'Orders are placed with the store, not with OnePress, so the store can help fastest with payment, delivery, sizes and returns. Look for the help or contact link on the store’s site.'**
  String get infoContactOrderBody;

  /// No description provided for @infoContactDataHeading.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get infoContactDataHeading;

  /// No description provided for @infoContactDataBody.
  ///
  /// In en, this message translates to:
  /// **'To ask what we hold about you or to have it deleted, email us from the address on your OnePress account.'**
  String get infoContactDataBody;

  /// No description provided for @infoContactEmailUs.
  ///
  /// In en, this message translates to:
  /// **'Email us'**
  String get infoContactEmailUs;

  /// No description provided for @infoContactCopyAddress.
  ///
  /// In en, this message translates to:
  /// **'Copy address'**
  String get infoContactCopyAddress;

  /// No description provided for @infoContactCopied.
  ///
  /// In en, this message translates to:
  /// **'Email address copied'**
  String get infoContactCopied;

  /// No description provided for @infoPrivacyEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get infoPrivacyEyebrow;

  /// No description provided for @infoPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your privacy'**
  String get infoPrivacyTitle;

  /// No description provided for @infoPrivacyIntro.
  ///
  /// In en, this message translates to:
  /// **'This policy explains what OnePress keeps about you, where it is kept and what happens when you follow a link to a store.'**
  String get infoPrivacyIntro;

  /// No description provided for @infoPrivacyKeepHeading.
  ///
  /// In en, this message translates to:
  /// **'What we keep'**
  String get infoPrivacyKeepHeading;

  /// No description provided for @infoPrivacyKeepBody.
  ///
  /// In en, this message translates to:
  /// **'To remember your choices between visits, OnePress stores:'**
  String get infoPrivacyKeepBody;

  /// No description provided for @infoPrivacyKeepAccount.
  ///
  /// In en, this message translates to:
  /// **'Your name and email, if you create an account.'**
  String get infoPrivacyKeepAccount;

  /// No description provided for @infoPrivacyKeepItems.
  ///
  /// In en, this message translates to:
  /// **'Items you save, looks you build and your recent searches.'**
  String get infoPrivacyKeepItems;

  /// No description provided for @infoPrivacyKeepSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings such as dark mode, sizes, preferred stores and price-drop alerts.'**
  String get infoPrivacyKeepSettings;

  /// No description provided for @infoPrivacyWhereHeading.
  ///
  /// In en, this message translates to:
  /// **'Where it is kept'**
  String get infoPrivacyWhereHeading;

  /// No description provided for @infoPrivacyWhereBody.
  ///
  /// In en, this message translates to:
  /// **'This information is saved in your browser or on your device. Clearing your browser or app data removes all of it; logging out removes your sign-in. We do not sell it, and we do not share it with advertisers.'**
  String get infoPrivacyWhereBody;

  /// No description provided for @infoPrivacyLinksHeading.
  ///
  /// In en, this message translates to:
  /// **'Links to stores'**
  String get infoPrivacyLinksHeading;

  /// No description provided for @infoPrivacyLinksBody.
  ///
  /// In en, this message translates to:
  /// **'When you open a product on Amazon.com.tr, Trendyol or Shein, you leave OnePress. The store may set its own cookies, including an affiliate cookie that tells it OnePress sent you. What happens next is covered by that store’s privacy policy.'**
  String get infoPrivacyLinksBody;

  /// No description provided for @infoPrivacyChoicesHeading.
  ///
  /// In en, this message translates to:
  /// **'Your choices'**
  String get infoPrivacyChoicesHeading;

  /// No description provided for @infoPrivacyChoicesBody.
  ///
  /// In en, this message translates to:
  /// **'You can use OnePress as a guest without an account. You can ask us what we hold about you, or ask us to delete it, by emailing {email}.'**
  String infoPrivacyChoicesBody(String email);

  /// No description provided for @infoPrivacyChangesHeading.
  ///
  /// In en, this message translates to:
  /// **'Changes'**
  String get infoPrivacyChangesHeading;

  /// No description provided for @infoPrivacyChangesBody.
  ///
  /// In en, this message translates to:
  /// **'If this policy changes, we will update the date at the top of this page.'**
  String get infoPrivacyChangesBody;

  /// No description provided for @infoTermsEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get infoTermsEyebrow;

  /// No description provided for @infoTermsTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get infoTermsTitle;

  /// No description provided for @infoTermsIntro.
  ///
  /// In en, this message translates to:
  /// **'By using OnePress you agree to these terms. Please read them together with our Privacy Policy.'**
  String get infoTermsIntro;

  /// No description provided for @infoTermsServiceHeading.
  ///
  /// In en, this message translates to:
  /// **'Our service'**
  String get infoTermsServiceHeading;

  /// No description provided for @infoTermsServiceBody.
  ///
  /// In en, this message translates to:
  /// **'OnePress helps you find and compare products sold by Amazon.com.tr, Trendyol and Shein. We are not the seller of any product and are not a party to your purchase.'**
  String get infoTermsServiceBody;

  /// No description provided for @infoTermsPricesHeading.
  ///
  /// In en, this message translates to:
  /// **'Prices and stock'**
  String get infoTermsPricesHeading;

  /// No description provided for @infoTermsPricesBody.
  ///
  /// In en, this message translates to:
  /// **'We show prices and availability as we last saw them. Stores change them often, so the price and stock on the store’s site at checkout are the ones that apply.'**
  String get infoTermsPricesBody;

  /// No description provided for @infoTermsBuyingHeading.
  ///
  /// In en, this message translates to:
  /// **'Buying from a store'**
  String get infoTermsBuyingHeading;

  /// No description provided for @infoTermsBuyingBody.
  ///
  /// In en, this message translates to:
  /// **'Payment, delivery, returns, refunds and warranties are handled by the store you buy from, under that store’s own terms.'**
  String get infoTermsBuyingBody;

  /// No description provided for @infoTermsAccountHeading.
  ///
  /// In en, this message translates to:
  /// **'Your account'**
  String get infoTermsAccountHeading;

  /// No description provided for @infoTermsAccountBody.
  ///
  /// In en, this message translates to:
  /// **'Keep your login details private. You are responsible for activity on your account. You can stop using OnePress at any time.'**
  String get infoTermsAccountBody;

  /// No description provided for @infoTermsFairUseHeading.
  ///
  /// In en, this message translates to:
  /// **'Fair use'**
  String get infoTermsFairUseHeading;

  /// No description provided for @infoTermsFairUseBody.
  ///
  /// In en, this message translates to:
  /// **'Don’t misuse OnePress, for example by copying the catalogue in bulk, interfering with the site or using it for anything unlawful.'**
  String get infoTermsFairUseBody;

  /// No description provided for @infoTermsLiabilityHeading.
  ///
  /// In en, this message translates to:
  /// **'Liability'**
  String get infoTermsLiabilityHeading;

  /// No description provided for @infoTermsLiabilityBody.
  ///
  /// In en, this message translates to:
  /// **'OnePress is provided as it is. We work to keep it accurate and available but cannot promise it will always be. We are not responsible for products, orders or services provided by stores.'**
  String get infoTermsLiabilityBody;

  /// No description provided for @infoTermsContactHeading.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get infoTermsContactHeading;

  /// No description provided for @infoTermsContactBody.
  ///
  /// In en, this message translates to:
  /// **'Questions about these terms: {email}.'**
  String infoTermsContactBody(String email);

  /// No description provided for @infoAffiliateEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Affiliate disclosure'**
  String get infoAffiliateEyebrow;

  /// No description provided for @infoAffiliateTitle.
  ///
  /// In en, this message translates to:
  /// **'How OnePress is paid'**
  String get infoAffiliateTitle;

  /// No description provided for @infoAffiliateIntro.
  ///
  /// In en, this message translates to:
  /// **'OnePress is free to use. We are paid through affiliate links, and we want you to know exactly how that works.'**
  String get infoAffiliateIntro;

  /// No description provided for @infoAffiliateLinksHeading.
  ///
  /// In en, this message translates to:
  /// **'Affiliate links'**
  String get infoAffiliateLinksHeading;

  /// No description provided for @infoAffiliateLinksBody.
  ///
  /// In en, this message translates to:
  /// **'Many “Buy on …” buttons and store links on OnePress are affiliate links. If you follow one and buy something, the store may pay us a commission. You pay the same price either way.'**
  String get infoAffiliateLinksBody;

  /// No description provided for @infoAffiliateAmazonHeading.
  ///
  /// In en, this message translates to:
  /// **'Amazon Associates'**
  String get infoAffiliateAmazonHeading;

  /// The sentence Amazon Associates requires members to display. English must match OPSite.amazonDisclosure exactly.
  ///
  /// In en, this message translates to:
  /// **'As an Amazon Associate, we earn from qualifying purchases.'**
  String get infoAffiliateAmazonBody;

  /// No description provided for @infoAffiliateOtherHeading.
  ///
  /// In en, this message translates to:
  /// **'Other stores'**
  String get infoAffiliateOtherHeading;

  /// No description provided for @infoAffiliateOtherBody.
  ///
  /// In en, this message translates to:
  /// **'OnePress may also take part in affiliate programmes run by Trendyol and Shein, or by networks that work with them.'**
  String get infoAffiliateOtherBody;

  /// No description provided for @infoAffiliateFairHeading.
  ///
  /// In en, this message translates to:
  /// **'Our results stay fair'**
  String get infoAffiliateFairHeading;

  /// No description provided for @infoAffiliateFairBody.
  ///
  /// In en, this message translates to:
  /// **'Commissions never change which products we show or the order of prices. The cheapest offer is marked as the best price, whichever store it comes from.'**
  String get infoAffiliateFairBody;

  /// No description provided for @outfitPieceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'That piece isn\'t available to try on any more.'**
  String get outfitPieceUnavailable;

  /// No description provided for @outfitLookCleared.
  ///
  /// In en, this message translates to:
  /// **'Look cleared'**
  String get outfitLookCleared;

  /// No description provided for @outfitUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get outfitUndo;

  /// No description provided for @outfitLookSaved.
  ///
  /// In en, this message translates to:
  /// **'{name} saved'**
  String outfitLookSaved(String name);

  /// No description provided for @outfitLookAlreadySaved.
  ///
  /// In en, this message translates to:
  /// **'{name} is already saved'**
  String outfitLookAlreadySaved(String name);

  /// No description provided for @outfitView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get outfitView;

  /// No description provided for @outfitLookName.
  ///
  /// In en, this message translates to:
  /// **'Look {number}'**
  String outfitLookName(int number);

  /// No description provided for @outfitLoadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the wardrobe'**
  String get outfitLoadErrorTitle;

  /// No description provided for @outfitLoadErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get outfitLoadErrorMessage;

  /// No description provided for @outfitTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get outfitTryAgain;

  /// No description provided for @outfitDressTheModel.
  ///
  /// In en, this message translates to:
  /// **'Dress the model.'**
  String get outfitDressTheModel;

  /// No description provided for @outfitShuffle.
  ///
  /// In en, this message translates to:
  /// **'Shuffle a look'**
  String get outfitShuffle;

  /// No description provided for @outfitClear.
  ///
  /// In en, this message translates to:
  /// **'Clear the look'**
  String get outfitClear;

  /// No description provided for @outfitBuilderTitle.
  ///
  /// In en, this message translates to:
  /// **'Outfit Builder'**
  String get outfitBuilderTitle;

  /// No description provided for @outfitIntro.
  ///
  /// In en, this message translates to:
  /// **'Tap a top, bottom and shoes to try them on. Every piece is priced at the store that sells it cheapest, so the whole look costs as little as it can.'**
  String get outfitIntro;

  /// No description provided for @outfitOnTheModel.
  ///
  /// In en, this message translates to:
  /// **'On the model'**
  String get outfitOnTheModel;

  /// No description provided for @outfitNothingOnYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing on yet'**
  String get outfitNothingOnYet;

  /// No description provided for @outfitWholeLook.
  ///
  /// In en, this message translates to:
  /// **'Whole look'**
  String get outfitWholeLook;

  /// No description provided for @outfitBuyTheLook.
  ///
  /// In en, this message translates to:
  /// **'Buy the look'**
  String get outfitBuyTheLook;

  /// No description provided for @outfitTapAPiece.
  ///
  /// In en, this message translates to:
  /// **'Tap a piece below'**
  String get outfitTapAPiece;

  /// No description provided for @outfitNoneOn.
  ///
  /// In en, this message translates to:
  /// **'None on'**
  String get outfitNoneOn;

  /// No description provided for @outfitWearing.
  ///
  /// In en, this message translates to:
  /// **'Wearing {title}'**
  String outfitWearing(String title);

  /// No description provided for @outfitAddTop.
  ///
  /// In en, this message translates to:
  /// **'Add a top or dress'**
  String get outfitAddTop;

  /// No description provided for @outfitAddBottom.
  ///
  /// In en, this message translates to:
  /// **'Add a bottom'**
  String get outfitAddBottom;

  /// No description provided for @outfitAddShoes.
  ///
  /// In en, this message translates to:
  /// **'Add shoes'**
  String get outfitAddShoes;

  /// No description provided for @outfitListSeparator.
  ///
  /// In en, this message translates to:
  /// **', '**
  String get outfitListSeparator;

  /// No description provided for @outfitListAnd.
  ///
  /// In en, this message translates to:
  /// **'{items} and {last}'**
  String outfitListAnd(String items, String last);

  /// No description provided for @outfitPieceTileOn.
  ///
  /// In en, this message translates to:
  /// **'{title}, {price} on {store}, on the model, tap to take off'**
  String outfitPieceTileOn(String title, String price, String store);

  /// No description provided for @outfitPieceTileOff.
  ///
  /// In en, this message translates to:
  /// **'{title}, {price} on {store}, tap to try on'**
  String outfitPieceTileOff(String title, String price, String store);

  /// No description provided for @outfitSale.
  ///
  /// In en, this message translates to:
  /// **'Sale'**
  String get outfitSale;

  /// No description provided for @outfitYourLook.
  ///
  /// In en, this message translates to:
  /// **'Your look'**
  String get outfitYourLook;

  /// No description provided for @outfitNothingOnModel.
  ///
  /// In en, this message translates to:
  /// **'Nothing on the model yet.'**
  String get outfitNothingOnModel;

  /// No description provided for @outfitSaves.
  ///
  /// In en, this message translates to:
  /// **'Saves {amount}'**
  String outfitSaves(String amount);

  /// No description provided for @outfitEachPieceFrom.
  ///
  /// In en, this message translates to:
  /// **'Each piece from its cheapest store: {stores}.'**
  String outfitEachPieceFrom(String stores);

  /// No description provided for @outfitSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get outfitSaved;

  /// No description provided for @outfitSaveLook.
  ///
  /// In en, this message translates to:
  /// **'Save look'**
  String get outfitSaveLook;

  /// No description provided for @outfitPieceRowSemantics.
  ///
  /// In en, this message translates to:
  /// **'{title}, {price} on {store}. Open details'**
  String outfitPieceRowSemantics(String title, String price, String store);

  /// No description provided for @outfitTakeOff.
  ///
  /// In en, this message translates to:
  /// **'Take off {title}'**
  String outfitTakeOff(String title);

  /// No description provided for @outfitPieceCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} piece} other{{count} pieces}}'**
  String outfitPieceCount(int count);

  /// No description provided for @outfitStoreCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} store} other{{count} stores}}'**
  String outfitStoreCount(int count);

  /// No description provided for @outfitBuySheetIntro.
  ///
  /// In en, this message translates to:
  /// **'Each piece opens on the store that sells it cheapest. You check out on their site.'**
  String get outfitBuySheetIntro;

  /// No description provided for @outfitBuyPieceSemantics.
  ///
  /// In en, this message translates to:
  /// **'Buy {title} on {store}, opens in a new tab'**
  String outfitBuyPieceSemantics(String title, String store);

  /// No description provided for @outfitPhotoDress.
  ///
  /// In en, this message translates to:
  /// **'Dress'**
  String get outfitPhotoDress;

  /// No description provided for @outfitPhotoTop.
  ///
  /// In en, this message translates to:
  /// **'Top'**
  String get outfitPhotoTop;

  /// No description provided for @outfitPhotoBottom.
  ///
  /// In en, this message translates to:
  /// **'Bottom'**
  String get outfitPhotoBottom;

  /// No description provided for @outfitPhotoShoes.
  ///
  /// In en, this message translates to:
  /// **'Shoes'**
  String get outfitPhotoShoes;

  /// No description provided for @outfitNoTopYet.
  ///
  /// In en, this message translates to:
  /// **'No top yet'**
  String get outfitNoTopYet;

  /// No description provided for @outfitNoBottomYet.
  ///
  /// In en, this message translates to:
  /// **'No bottom yet'**
  String get outfitNoBottomYet;

  /// No description provided for @outfitNoShoesYet.
  ///
  /// In en, this message translates to:
  /// **'No shoes yet'**
  String get outfitNoShoesYet;

  /// No description provided for @outfitPhotoSemantics.
  ///
  /// In en, this message translates to:
  /// **'{label}: {name}, photo. Opens the product'**
  String outfitPhotoSemantics(String label, String name);

  /// No description provided for @outfitBaseLayers.
  ///
  /// In en, this message translates to:
  /// **'base layers'**
  String get outfitBaseLayers;

  /// No description provided for @modelLabel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get modelLabel;

  /// No description provided for @modelSkinTone.
  ///
  /// In en, this message translates to:
  /// **'Skin tone'**
  String get modelSkinTone;

  /// No description provided for @modelSkinToneOption.
  ///
  /// In en, this message translates to:
  /// **'{tone} skin tone'**
  String modelSkinToneOption(String tone);

  /// No description provided for @modelHaircut.
  ///
  /// In en, this message translates to:
  /// **'Haircut'**
  String get modelHaircut;

  /// No description provided for @modelHairColour.
  ///
  /// In en, this message translates to:
  /// **'Hair colour'**
  String get modelHairColour;

  /// No description provided for @modelHairOption.
  ///
  /// In en, this message translates to:
  /// **'{colour} hair'**
  String modelHairOption(String colour);

  /// No description provided for @modelHijabColour.
  ///
  /// In en, this message translates to:
  /// **'Hijab colour'**
  String get modelHijabColour;

  /// No description provided for @modelHijabOption.
  ///
  /// In en, this message translates to:
  /// **'{colour} hijab'**
  String modelHijabOption(String colour);

  /// No description provided for @modelHijab.
  ///
  /// In en, this message translates to:
  /// **'Hijab'**
  String get modelHijab;

  /// No description provided for @modelSunglasses.
  ///
  /// In en, this message translates to:
  /// **'Sunglasses'**
  String get modelSunglasses;

  /// No description provided for @modelJewellery.
  ///
  /// In en, this message translates to:
  /// **'Jewellery'**
  String get modelJewellery;

  /// No description provided for @modelDescribeHair.
  ///
  /// In en, this message translates to:
  /// **'{figure} model with {tone} skin tone and {colour} {cut} hair, wearing {outfit}'**
  String modelDescribeHair(
    String figure,
    String tone,
    String colour,
    String cut,
    String outfit,
  );

  /// No description provided for @modelDescribeHijab.
  ///
  /// In en, this message translates to:
  /// **'{figure} model with {tone} skin tone and a {colour} hijab, wearing {outfit}'**
  String modelDescribeHijab(
    String figure,
    String tone,
    String colour,
    String outfit,
  );

  /// No description provided for @modelWithSunglasses.
  ///
  /// In en, this message translates to:
  /// **'{description}, sunglasses'**
  String modelWithSunglasses(String description);

  /// No description provided for @modelWithJewellery.
  ///
  /// In en, this message translates to:
  /// **'{description}, jewellery'**
  String modelWithJewellery(String description);

  /// No description provided for @outfitAddJacket.
  ///
  /// In en, this message translates to:
  /// **'Add a jacket'**
  String get outfitAddJacket;

  /// No description provided for @outfitAddAccessory.
  ///
  /// In en, this message translates to:
  /// **'Add a bag or watch'**
  String get outfitAddAccessory;

  /// No description provided for @outfitPhotoJacket.
  ///
  /// In en, this message translates to:
  /// **'Jacket'**
  String get outfitPhotoJacket;

  /// No description provided for @outfitPhotoAccessory.
  ///
  /// In en, this message translates to:
  /// **'Accessory'**
  String get outfitPhotoAccessory;

  /// No description provided for @outfitNoJacketYet.
  ///
  /// In en, this message translates to:
  /// **'No jacket yet'**
  String get outfitNoJacketYet;

  /// No description provided for @outfitNoAccessoryYet.
  ///
  /// In en, this message translates to:
  /// **'No accessory yet'**
  String get outfitNoAccessoryYet;

  /// Under a piece in "Your look" that has no picture on the model yet.
  ///
  /// In en, this message translates to:
  /// **'Preview coming soon'**
  String get outfitPreviewComingSoon;

  /// No description provided for @modelBody.
  ///
  /// In en, this message translates to:
  /// **'Body'**
  String get modelBody;

  /// No description provided for @modelHeight.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get modelHeight;

  /// No description provided for @modelWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get modelWeight;

  /// No description provided for @modelHeightValue.
  ///
  /// In en, this message translates to:
  /// **'{cm} cm'**
  String modelHeightValue(int cm);

  /// No description provided for @modelWeightValue.
  ///
  /// In en, this message translates to:
  /// **'{kg} kg'**
  String modelWeightValue(int kg);

  /// No description provided for @modelBodyReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get modelBodyReset;

  /// Under a slot heading in the Outfit Builder when the shop has no products for it yet.
  ///
  /// In en, this message translates to:
  /// **'No pieces here yet. They\'ll show up as soon as products are added to the shop.'**
  String get outfitNoPieces;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get commonView;

  /// No description provided for @commonCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get commonCompare;

  /// No description provided for @commonTryOn.
  ///
  /// In en, this message translates to:
  /// **'Try on'**
  String get commonTryOn;

  /// No description provided for @commonTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get commonTryAgain;

  /// No description provided for @deferredLoadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'This page didn’t load'**
  String get deferredLoadErrorTitle;

  /// No description provided for @deferredLoadErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get deferredLoadErrorMessage;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonOr.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get commonOr;

  /// No description provided for @commonSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get commonSearch;

  /// No description provided for @commonSearchStoresHint.
  ///
  /// In en, this message translates to:
  /// **'Search Amazon.com.tr, Trendyol and Shein'**
  String get commonSearchStoresHint;

  /// No description provided for @commonClearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get commonClearSearch;

  /// No description provided for @commonShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get commonShowPassword;

  /// No description provided for @commonHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get commonHidePassword;

  /// No description provided for @commonPriceDropped.
  ///
  /// In en, this message translates to:
  /// **'Price dropped'**
  String get commonPriceDropped;

  /// No description provided for @commonSale.
  ///
  /// In en, this message translates to:
  /// **'Sale'**
  String get commonSale;

  /// No description provided for @commonBuyOn.
  ///
  /// In en, this message translates to:
  /// **'Buy on {store}'**
  String commonBuyOn(String store);

  /// No description provided for @commonBuyOnFor.
  ///
  /// In en, this message translates to:
  /// **'Buy on {store} for {price}'**
  String commonBuyOnFor(String store, String price);

  /// No description provided for @commonRemoveItem.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String commonRemoveItem(String name);

  /// No description provided for @commonButtonLoading.
  ///
  /// In en, this message translates to:
  /// **'{label}, loading'**
  String commonButtonLoading(String label);

  /// No description provided for @commonButtonDone.
  ///
  /// In en, this message translates to:
  /// **'{label}, done'**
  String commonButtonDone(String label);

  /// No description provided for @commonFromStore.
  ///
  /// In en, this message translates to:
  /// **'From {store}'**
  String commonFromStore(String store);

  /// No description provided for @commonPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Price {price}'**
  String commonPriceLabel(String price);

  /// No description provided for @commonPriceOnSaleLabel.
  ///
  /// In en, this message translates to:
  /// **'Price {price}, was {was}, {pct} percent off'**
  String commonPriceOnSaleLabel(String price, String was, int pct);

  /// No description provided for @commonPercentOff.
  ///
  /// In en, this message translates to:
  /// **'-{pct}%'**
  String commonPercentOff(int pct);

  /// No description provided for @commonRatedOutOf5.
  ///
  /// In en, this message translates to:
  /// **'Rated {rating} out of 5'**
  String commonRatedOutOf5(String rating);

  /// No description provided for @commonRatedOutOf5WithReviews.
  ///
  /// In en, this message translates to:
  /// **'Rated {rating} out of 5 from {count, plural, =1{{count} review} other{{count} reviews}}'**
  String commonRatedOutOf5WithReviews(String rating, int count);

  /// No description provided for @commonThousands.
  ///
  /// In en, this message translates to:
  /// **'{value}k'**
  String commonThousands(String value);

  /// No description provided for @commonEndsIn.
  ///
  /// In en, this message translates to:
  /// **'Ends in {hours} hours {minutes} minutes'**
  String commonEndsIn(int hours, int minutes);

  /// No description provided for @commonBestSellerNumber.
  ///
  /// In en, this message translates to:
  /// **'Best seller number {rank}'**
  String commonBestSellerNumber(int rank);

  /// No description provided for @commonStoreCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} store} other{{count} stores}}'**
  String commonStoreCount(int count);

  /// No description provided for @commonProductCardLabel.
  ///
  /// In en, this message translates to:
  /// **'{name}, {price} on {store}'**
  String commonProductCardLabel(String name, String price, String store);

  /// No description provided for @commonProductCardLabelDropped.
  ///
  /// In en, this message translates to:
  /// **'{name}, {price} on {store}, price dropped'**
  String commonProductCardLabelDropped(String name, String price, String store);

  /// No description provided for @commonProfilePicture.
  ///
  /// In en, this message translates to:
  /// **'{name}, profile picture'**
  String commonProfilePicture(String name);

  /// No description provided for @productCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get productCopyLink;

  /// No description provided for @productLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied.'**
  String get productLinkCopied;

  /// No description provided for @productRemoveFromSaved.
  ///
  /// In en, this message translates to:
  /// **'Remove from Saved'**
  String get productRemoveFromSaved;

  /// No description provided for @productSavedToast.
  ///
  /// In en, this message translates to:
  /// **'Saved. Find it any time in Saved.'**
  String get productSavedToast;

  /// No description provided for @productRemovedToast.
  ///
  /// In en, this message translates to:
  /// **'Removed from Saved.'**
  String get productRemovedToast;

  /// No description provided for @productBreadcrumb.
  ///
  /// In en, this message translates to:
  /// **'Home  /  {category}  /  {subcategory}  /  {title}'**
  String productBreadcrumb(String category, String subcategory, String title);

  /// No description provided for @productNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t find that product'**
  String get productNotFoundTitle;

  /// No description provided for @productNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'It may have sold out everywhere or the link is out of date. Try searching for it instead.'**
  String get productNotFoundMessage;

  /// No description provided for @productBackToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get productBackToHome;

  /// No description provided for @productViewFront.
  ///
  /// In en, this message translates to:
  /// **'Front view'**
  String get productViewFront;

  /// No description provided for @productViewCloseUp.
  ///
  /// In en, this message translates to:
  /// **'Close-up'**
  String get productViewCloseUp;

  /// No description provided for @productViewAngled.
  ///
  /// In en, this message translates to:
  /// **'Angled view'**
  String get productViewAngled;

  /// No description provided for @productArtLabel.
  ///
  /// In en, this message translates to:
  /// **'{title}, {view}'**
  String productArtLabel(String title, String view);

  /// No description provided for @productShowReviews.
  ///
  /// In en, this message translates to:
  /// **'Show reviews'**
  String get productShowReviews;

  /// No description provided for @productCheapestAt.
  ///
  /// In en, this message translates to:
  /// **'Cheapest at'**
  String get productCheapestAt;

  /// No description provided for @productSoldBy.
  ///
  /// In en, this message translates to:
  /// **'Sold by'**
  String get productSoldBy;

  /// No description provided for @productOutOfStores.
  ///
  /// In en, this message translates to:
  /// **'out of {count, plural, =1{{count} store} other{{count} stores}}'**
  String productOutOfStores(int count);

  /// No description provided for @productPriceDownFrom.
  ///
  /// In en, this message translates to:
  /// **'Down {amount} from {previous}'**
  String productPriceDownFrom(String amount, String previous);

  /// No description provided for @productDealEndsIn.
  ///
  /// In en, this message translates to:
  /// **'Deal ends in'**
  String get productDealEndsIn;

  /// No description provided for @productColourLabel.
  ///
  /// In en, this message translates to:
  /// **'Colour: '**
  String get productColourLabel;

  /// No description provided for @productSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get productSize;

  /// No description provided for @productSizeOption.
  ///
  /// In en, this message translates to:
  /// **'Size {size}'**
  String productSizeOption(String size);

  /// No description provided for @productConfirmSize.
  ///
  /// In en, this message translates to:
  /// **'You’ll confirm your size on the store’s site.'**
  String get productConfirmSize;

  /// No description provided for @productTryOnModel.
  ///
  /// In en, this message translates to:
  /// **'Try it on the model'**
  String get productTryOnModel;

  /// No description provided for @productDeliveryNote.
  ///
  /// In en, this message translates to:
  /// **'You pay and get delivery from the store itself. OnePress just finds you the best price.'**
  String get productDeliveryNote;

  /// No description provided for @productComparePrices.
  ///
  /// In en, this message translates to:
  /// **'Compare prices'**
  String get productComparePrices;

  /// No description provided for @productSamePiecePrices.
  ///
  /// In en, this message translates to:
  /// **'Same piece, {count, plural, =1{{count} price} other{{count} prices}}.'**
  String productSamePiecePrices(int count);

  /// No description provided for @productWhereToBuy.
  ///
  /// In en, this message translates to:
  /// **'Where to buy it.'**
  String get productWhereToBuy;

  /// No description provided for @productSavingNote.
  ///
  /// In en, this message translates to:
  /// **'Buying at {store} saves you {amount} compared with {other}.'**
  String productSavingNote(String store, String amount, String other);

  /// No description provided for @productPricesNote.
  ///
  /// In en, this message translates to:
  /// **'Prices in Turkish lira.'**
  String get productPricesNote;

  /// No description provided for @productCheapest.
  ///
  /// In en, this message translates to:
  /// **'Cheapest'**
  String get productCheapest;

  /// No description provided for @productVisitStore.
  ///
  /// In en, this message translates to:
  /// **'Visit store'**
  String get productVisitStore;

  /// No description provided for @productNotSoldHere.
  ///
  /// In en, this message translates to:
  /// **'Not sold here'**
  String get productNotSoldHere;

  /// No description provided for @productTabDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get productTabDetails;

  /// No description provided for @productTabReviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get productTabReviews;

  /// No description provided for @productTabSpecs.
  ///
  /// In en, this message translates to:
  /// **'Specs'**
  String get productTabSpecs;

  /// No description provided for @productSpecBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get productSpecBrand;

  /// No description provided for @productSpecCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get productSpecCategory;

  /// No description provided for @productSpecSoldAt.
  ///
  /// In en, this message translates to:
  /// **'Sold at'**
  String get productSpecSoldAt;

  /// No description provided for @productReviewsAcrossStores.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} review across all stores} other{{count} reviews across all stores}}'**
  String productReviewsAcrossStores(int count);

  /// No description provided for @productReviewsNote.
  ///
  /// In en, this message translates to:
  /// **'Reviews are written by shoppers on each store’s site. Read them there before you buy.'**
  String get productReviewsNote;

  /// No description provided for @productReviewsOn.
  ///
  /// In en, this message translates to:
  /// **'Reviews on {store}'**
  String productReviewsOn(String store);

  /// No description provided for @productStyleIt.
  ///
  /// In en, this message translates to:
  /// **'Style it'**
  String get productStyleIt;

  /// No description provided for @productMoreLikeThis.
  ///
  /// In en, this message translates to:
  /// **'More like this'**
  String get productMoreLikeThis;

  /// No description provided for @productCompleteTheLook.
  ///
  /// In en, this message translates to:
  /// **'Complete the look'**
  String get productCompleteTheLook;

  /// No description provided for @productYouMightLike.
  ///
  /// In en, this message translates to:
  /// **'You might also like'**
  String get productYouMightLike;

  /// No description provided for @productAtStore.
  ///
  /// In en, this message translates to:
  /// **'at {store}'**
  String productAtStore(String store);

  /// No description provided for @productBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get productBuy;

  /// No description provided for @compareLoadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load these products'**
  String get compareLoadErrorTitle;

  /// No description provided for @compareLoadErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get compareLoadErrorMessage;

  /// No description provided for @comparePickTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick 2 or 3 products to compare'**
  String get comparePickTitle;

  /// No description provided for @comparePickMessage.
  ///
  /// In en, this message translates to:
  /// **'In search results, tap the compare button on each product, then tap Compare.'**
  String get comparePickMessage;

  /// No description provided for @compareGoToSearch.
  ///
  /// In en, this message translates to:
  /// **'Go to search'**
  String get compareGoToSearch;

  /// No description provided for @compareSideBySide.
  ///
  /// In en, this message translates to:
  /// **'Side by side'**
  String get compareSideBySide;

  /// No description provided for @compareIntro.
  ///
  /// In en, this message translates to:
  /// **'Every store’s price in Turkish lira. The best value in each row is highlighted.'**
  String get compareIntro;

  /// No description provided for @compareDifferentTypesNote.
  ///
  /// In en, this message translates to:
  /// **'These items are different types, so prices aren’t directly comparable.'**
  String get compareDifferentTypesNote;

  /// No description provided for @compareRowBestPrice.
  ///
  /// In en, this message translates to:
  /// **'Best price'**
  String get compareRowBestPrice;

  /// No description provided for @compareLowestPrice.
  ///
  /// In en, this message translates to:
  /// **'Lowest price'**
  String get compareLowestPrice;

  /// No description provided for @compareRowRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get compareRowRating;

  /// No description provided for @compareRatingReviews.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{rating} · {count} review} other{{rating} · {count} reviews}}'**
  String compareRatingReviews(String rating, int count);

  /// No description provided for @compareRowCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get compareRowCategory;

  /// No description provided for @compareRowColours.
  ///
  /// In en, this message translates to:
  /// **'Colours'**
  String get compareRowColours;

  /// No description provided for @compareRowSizes.
  ///
  /// In en, this message translates to:
  /// **'Sizes'**
  String get compareRowSizes;

  /// No description provided for @compareBuyTitleOnFor.
  ///
  /// In en, this message translates to:
  /// **'Buy {title} on {store} for {price}'**
  String compareBuyTitleOnFor(String title, String store, String price);

  /// No description provided for @compareTryTitleOnModel.
  ///
  /// In en, this message translates to:
  /// **'Try {title} on the model'**
  String compareTryTitleOnModel(String title);

  /// No description provided for @compareAddProductHint.
  ///
  /// In en, this message translates to:
  /// **'Add a product to compare'**
  String get compareAddProductHint;

  /// No description provided for @compareAddProduct.
  ///
  /// In en, this message translates to:
  /// **'Add a product'**
  String get compareAddProduct;

  /// No description provided for @compareLimitToast.
  ///
  /// In en, this message translates to:
  /// **'You can compare up to {max} products. Untick one first.'**
  String compareLimitToast(int max);

  /// No description provided for @compareProductLabel.
  ///
  /// In en, this message translates to:
  /// **'Compare {name}'**
  String compareProductLabel(String name);

  /// No description provided for @compareRemoveFrom.
  ///
  /// In en, this message translates to:
  /// **'Remove from compare'**
  String get compareRemoveFrom;

  /// No description provided for @compareAddTo.
  ///
  /// In en, this message translates to:
  /// **'Add to compare'**
  String get compareAddTo;

  /// No description provided for @compareRemoveNamed.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from compare'**
  String compareRemoveNamed(String name);

  /// No description provided for @compareSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max} selected'**
  String compareSelectedCount(int count, int max);

  /// No description provided for @compareReady.
  ///
  /// In en, this message translates to:
  /// **'Ready to compare'**
  String get compareReady;

  /// No description provided for @comparePickMore.
  ///
  /// In en, this message translates to:
  /// **'Pick {count} more to compare'**
  String comparePickMore(int count);

  /// No description provided for @compareClear.
  ///
  /// In en, this message translates to:
  /// **'Clear compare'**
  String get compareClear;

  /// No description provided for @compareTray.
  ///
  /// In en, this message translates to:
  /// **'Compare tray'**
  String get compareTray;

  /// No description provided for @productLoadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'This product didn’t load'**
  String get productLoadErrorTitle;

  /// Next to a price: when the store's price was last checked. time is a date and time such as 3 Dec, 14:05.
  ///
  /// In en, this message translates to:
  /// **'Updated {time}'**
  String productPriceUpdated(String time);

  /// No description provided for @productOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get productOutOfStock;

  /// No description provided for @amazonAlsoTitle.
  ///
  /// In en, this message translates to:
  /// **'Also look on Amazon.com'**
  String get amazonAlsoTitle;

  /// No description provided for @amazonAlsoBody.
  ///
  /// In en, this message translates to:
  /// **'See what Amazon.com has for “{query}”. Prices and delivery are shown on Amazon. This is an affiliate link.'**
  String amazonAlsoBody(String query);

  /// No description provided for @amazonAlsoButton.
  ///
  /// In en, this message translates to:
  /// **'Search Amazon.com'**
  String get amazonAlsoButton;

  /// No description provided for @aliexpressAlsoTitle.
  ///
  /// In en, this message translates to:
  /// **'Also look on AliExpress'**
  String get aliexpressAlsoTitle;

  /// No description provided for @aliexpressAlsoBody.
  ///
  /// In en, this message translates to:
  /// **'See what AliExpress has for “{query}”. Prices and delivery are shown on AliExpress. This is an affiliate link.'**
  String aliexpressAlsoBody(String query);

  /// No description provided for @aliexpressAlsoButton.
  ///
  /// In en, this message translates to:
  /// **'Search AliExpress'**
  String get aliexpressAlsoButton;

  /// No description provided for @reelRedSea.
  ///
  /// In en, this message translates to:
  /// **'Red Sea'**
  String get reelRedSea;

  /// No description provided for @reelGulfOfAden.
  ///
  /// In en, this message translates to:
  /// **'Gulf of Aden'**
  String get reelGulfOfAden;

  /// No description provided for @reelIndianOcean.
  ///
  /// In en, this message translates to:
  /// **'Indian Ocean'**
  String get reelIndianOcean;

  /// No description provided for @reelBabElMandeb.
  ///
  /// In en, this message translates to:
  /// **'Bab-el-Mandeb'**
  String get reelBabElMandeb;

  /// No description provided for @reelSeaTitle.
  ///
  /// In en, this message translates to:
  /// **'Red Sea & Gulf of Aden'**
  String get reelSeaTitle;

  /// No description provided for @reelSeaBody.
  ///
  /// In en, this message translates to:
  /// **'One of the world’s busiest shipping lanes, linking Europe and Asia, right on East Africa’s doorstep.'**
  String get reelSeaBody;

  /// No description provided for @reelKenya.
  ///
  /// In en, this message translates to:
  /// **'Mombasa, on the Indian Ocean, is East Africa’s biggest port.'**
  String get reelKenya;

  /// No description provided for @reelDjibouti.
  ///
  /// In en, this message translates to:
  /// **'Sits on the Bab-el-Mandeb strait, where the Red Sea meets the Gulf of Aden.'**
  String get reelDjibouti;

  /// No description provided for @reelSomalia.
  ///
  /// In en, this message translates to:
  /// **'Africa’s longest mainland coastline, along the Indian Ocean.'**
  String get reelSomalia;

  /// No description provided for @reelSomaliland.
  ///
  /// In en, this message translates to:
  /// **'The port of Berbera faces the Gulf of Aden.'**
  String get reelSomaliland;

  /// No description provided for @reelEthiopia.
  ///
  /// In en, this message translates to:
  /// **'Landlocked: most of its trade goes through the port of Djibouti.'**
  String get reelEthiopia;

  /// No description provided for @eagleTurkeyTitle.
  ///
  /// In en, this message translates to:
  /// **'Türkiye'**
  String get eagleTurkeyTitle;

  /// No description provided for @eagleTurkeyBody.
  ///
  /// In en, this message translates to:
  /// **'Home. Trendyol and Türkiye’s own shops, right on your doorstep.'**
  String get eagleTurkeyBody;

  /// No description provided for @eagleEuropeTitle.
  ///
  /// In en, this message translates to:
  /// **'Europe'**
  String get eagleEuropeTitle;

  /// No description provided for @eagleEuropeBody.
  ///
  /// In en, this message translates to:
  /// **'The brands Europe loves, a short flight away.'**
  String get eagleEuropeBody;

  /// No description provided for @eagleAmericaTitle.
  ///
  /// In en, this message translates to:
  /// **'America'**
  String get eagleAmericaTitle;

  /// No description provided for @eagleAmericaBody.
  ///
  /// In en, this message translates to:
  /// **'Amazon and the big American names.'**
  String get eagleAmericaBody;

  /// No description provided for @eagleAfricaTitle.
  ///
  /// In en, this message translates to:
  /// **'Africa'**
  String get eagleAfricaTitle;

  /// No description provided for @eagleAfricaBody.
  ///
  /// In en, this message translates to:
  /// **'Crafts, colour and new brands from a rising continent.'**
  String get eagleAfricaBody;

  /// No description provided for @eagleChinaTitle.
  ///
  /// In en, this message translates to:
  /// **'China'**
  String get eagleChinaTitle;

  /// No description provided for @eagleChinaBody.
  ///
  /// In en, this message translates to:
  /// **'Shein and the newest trends from Asia.'**
  String get eagleChinaBody;

  /// No description provided for @eagleWorldTitle.
  ///
  /// In en, this message translates to:
  /// **'The whole world'**
  String get eagleWorldTitle;

  /// No description provided for @eagleWorldBody.
  ///
  /// In en, this message translates to:
  /// **'One press brings the world’s shops home to you.'**
  String get eagleWorldBody;

  /// No description provided for @catWomen.
  ///
  /// In en, this message translates to:
  /// **'Women'**
  String get catWomen;

  /// No description provided for @catMen.
  ///
  /// In en, this message translates to:
  /// **'Men'**
  String get catMen;

  /// No description provided for @catTech.
  ///
  /// In en, this message translates to:
  /// **'Tech'**
  String get catTech;

  /// No description provided for @catHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get catHome;

  /// No description provided for @genderWomen.
  ///
  /// In en, this message translates to:
  /// **'Women'**
  String get genderWomen;

  /// No description provided for @genderMen.
  ///
  /// In en, this message translates to:
  /// **'Men'**
  String get genderMen;

  /// No description provided for @genderUnisex.
  ///
  /// In en, this message translates to:
  /// **'Unisex'**
  String get genderUnisex;

  /// No description provided for @subWomenDresses.
  ///
  /// In en, this message translates to:
  /// **'Dresses'**
  String get subWomenDresses;

  /// No description provided for @subWomenJeans.
  ///
  /// In en, this message translates to:
  /// **'Jeans'**
  String get subWomenJeans;

  /// No description provided for @subWomenActivewear.
  ///
  /// In en, this message translates to:
  /// **'Activewear'**
  String get subWomenActivewear;

  /// No description provided for @subWomenHandbags.
  ///
  /// In en, this message translates to:
  /// **'Handbags'**
  String get subWomenHandbags;

  /// No description provided for @subWomenShoes.
  ///
  /// In en, this message translates to:
  /// **'Shoes'**
  String get subWomenShoes;

  /// No description provided for @subWomenCoats.
  ///
  /// In en, this message translates to:
  /// **'Coats & Jackets'**
  String get subWomenCoats;

  /// No description provided for @subWomenSwimwear.
  ///
  /// In en, this message translates to:
  /// **'Swimwear'**
  String get subWomenSwimwear;

  /// No description provided for @subWomenBeauty.
  ///
  /// In en, this message translates to:
  /// **'Beauty'**
  String get subWomenBeauty;

  /// No description provided for @subWomenClothing.
  ///
  /// In en, this message translates to:
  /// **'Clothing'**
  String get subWomenClothing;

  /// No description provided for @subWomenAccessories.
  ///
  /// In en, this message translates to:
  /// **'Jewelry & Accessories'**
  String get subWomenAccessories;

  /// No description provided for @subMenJeans.
  ///
  /// In en, this message translates to:
  /// **'Jeans'**
  String get subMenJeans;

  /// No description provided for @subMenShirts.
  ///
  /// In en, this message translates to:
  /// **'Shirts & Tees'**
  String get subMenShirts;

  /// No description provided for @subMenOvershirts.
  ///
  /// In en, this message translates to:
  /// **'Overshirts'**
  String get subMenOvershirts;

  /// No description provided for @subMenSportswear.
  ///
  /// In en, this message translates to:
  /// **'Sportswear'**
  String get subMenSportswear;

  /// No description provided for @subMenShoes.
  ///
  /// In en, this message translates to:
  /// **'Shoes'**
  String get subMenShoes;

  /// No description provided for @subMenWatches.
  ///
  /// In en, this message translates to:
  /// **'Watches'**
  String get subMenWatches;

  /// No description provided for @subMenAccessories.
  ///
  /// In en, this message translates to:
  /// **'Wallets & Accessories'**
  String get subMenAccessories;

  /// No description provided for @subMenGrooming.
  ///
  /// In en, this message translates to:
  /// **'Grooming'**
  String get subMenGrooming;

  /// No description provided for @subMenCoats.
  ///
  /// In en, this message translates to:
  /// **'Coats & Jackets'**
  String get subMenCoats;

  /// No description provided for @subMenClothing.
  ///
  /// In en, this message translates to:
  /// **'Clothing'**
  String get subMenClothing;

  /// No description provided for @subTechAudio.
  ///
  /// In en, this message translates to:
  /// **'Earbuds & Headphones'**
  String get subTechAudio;

  /// No description provided for @subTechSmartwatches.
  ///
  /// In en, this message translates to:
  /// **'Smartwatches'**
  String get subTechSmartwatches;

  /// No description provided for @subTechPhoneAccessories.
  ///
  /// In en, this message translates to:
  /// **'Phone Accessories'**
  String get subTechPhoneAccessories;

  /// No description provided for @subTechChargers.
  ///
  /// In en, this message translates to:
  /// **'Chargers & Power Banks'**
  String get subTechChargers;

  /// No description provided for @subTechSpeakers.
  ///
  /// In en, this message translates to:
  /// **'Speakers'**
  String get subTechSpeakers;

  /// No description provided for @subTechGadgets.
  ///
  /// In en, this message translates to:
  /// **'Projectors & Gadgets'**
  String get subTechGadgets;

  /// No description provided for @subHomeLamps.
  ///
  /// In en, this message translates to:
  /// **'Lamps'**
  String get subHomeLamps;

  /// No description provided for @subHomeBedding.
  ///
  /// In en, this message translates to:
  /// **'Bedding'**
  String get subHomeBedding;

  /// No description provided for @subHomeKitchen.
  ///
  /// In en, this message translates to:
  /// **'Kitchen'**
  String get subHomeKitchen;

  /// No description provided for @subHomeStorage.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get subHomeStorage;

  /// No description provided for @subHomeDecor.
  ///
  /// In en, this message translates to:
  /// **'Decor & Candles'**
  String get subHomeDecor;

  /// No description provided for @subHomeOutdoor.
  ///
  /// In en, this message translates to:
  /// **'Outdoor & Sports'**
  String get subHomeOutdoor;

  /// No description provided for @sortRelevance.
  ///
  /// In en, this message translates to:
  /// **'Best match'**
  String get sortRelevance;

  /// No description provided for @sortPriceLow.
  ///
  /// In en, this message translates to:
  /// **'Price: low to high'**
  String get sortPriceLow;

  /// No description provided for @sortPriceHigh.
  ///
  /// In en, this message translates to:
  /// **'Price: high to low'**
  String get sortPriceHigh;

  /// No description provided for @sortRating.
  ///
  /// In en, this message translates to:
  /// **'Top rated'**
  String get sortRating;

  /// No description provided for @slotBottom.
  ///
  /// In en, this message translates to:
  /// **'Bottoms'**
  String get slotBottom;

  /// No description provided for @slotTop.
  ///
  /// In en, this message translates to:
  /// **'Tops & dresses'**
  String get slotTop;

  /// No description provided for @slotShoes.
  ///
  /// In en, this message translates to:
  /// **'Shoes'**
  String get slotShoes;

  /// No description provided for @garmentShirt.
  ///
  /// In en, this message translates to:
  /// **'Shirt'**
  String get garmentShirt;

  /// No description provided for @garmentTee.
  ///
  /// In en, this message translates to:
  /// **'Tee'**
  String get garmentTee;

  /// No description provided for @garmentKnit.
  ///
  /// In en, this message translates to:
  /// **'Knit'**
  String get garmentKnit;

  /// No description provided for @garmentDress.
  ///
  /// In en, this message translates to:
  /// **'Dress'**
  String get garmentDress;

  /// No description provided for @garmentRobe.
  ///
  /// In en, this message translates to:
  /// **'Abaya / robe'**
  String get garmentRobe;

  /// No description provided for @garmentTrousers.
  ///
  /// In en, this message translates to:
  /// **'Trousers'**
  String get garmentTrousers;

  /// No description provided for @garmentSkirt.
  ///
  /// In en, this message translates to:
  /// **'Skirt'**
  String get garmentSkirt;

  /// No description provided for @garmentShorts.
  ///
  /// In en, this message translates to:
  /// **'Shorts'**
  String get garmentShorts;

  /// No description provided for @garmentSneakers.
  ///
  /// In en, this message translates to:
  /// **'Sneakers'**
  String get garmentSneakers;

  /// No description provided for @garmentBoots.
  ///
  /// In en, this message translates to:
  /// **'Boots'**
  String get garmentBoots;

  /// No description provided for @skinLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get skinLight;

  /// No description provided for @skinLightMedium.
  ///
  /// In en, this message translates to:
  /// **'Light medium'**
  String get skinLightMedium;

  /// No description provided for @skinMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get skinMedium;

  /// No description provided for @skinMediumDeep.
  ///
  /// In en, this message translates to:
  /// **'Medium deep'**
  String get skinMediumDeep;

  /// No description provided for @skinDeep.
  ///
  /// In en, this message translates to:
  /// **'Deep'**
  String get skinDeep;

  /// No description provided for @figureWoman.
  ///
  /// In en, this message translates to:
  /// **'Woman'**
  String get figureWoman;

  /// No description provided for @figureMan.
  ///
  /// In en, this message translates to:
  /// **'Man'**
  String get figureMan;

  /// No description provided for @hairBlack.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get hairBlack;

  /// No description provided for @hairBrunette.
  ///
  /// In en, this message translates to:
  /// **'Brunette'**
  String get hairBrunette;

  /// No description provided for @hairBlonde.
  ///
  /// In en, this message translates to:
  /// **'Blonde'**
  String get hairBlonde;

  /// No description provided for @hairAuburn.
  ///
  /// In en, this message translates to:
  /// **'Auburn'**
  String get hairAuburn;

  /// No description provided for @hairPlatinum.
  ///
  /// In en, this message translates to:
  /// **'Platinum'**
  String get hairPlatinum;

  /// No description provided for @hairstyleLong.
  ///
  /// In en, this message translates to:
  /// **'Long'**
  String get hairstyleLong;

  /// No description provided for @hairstyleBob.
  ///
  /// In en, this message translates to:
  /// **'Bob'**
  String get hairstyleBob;

  /// No description provided for @hairstyleShort.
  ///
  /// In en, this message translates to:
  /// **'Short'**
  String get hairstyleShort;

  /// No description provided for @hairstyleMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get hairstyleMedium;

  /// No description provided for @hairstylePonytail.
  ///
  /// In en, this message translates to:
  /// **'Ponytail'**
  String get hairstylePonytail;

  /// No description provided for @hairstyleBraid.
  ///
  /// In en, this message translates to:
  /// **'Braid'**
  String get hairstyleBraid;

  /// No description provided for @hairstyleSwept.
  ///
  /// In en, this message translates to:
  /// **'Swept'**
  String get hairstyleSwept;

  /// No description provided for @hairstyleAfro.
  ///
  /// In en, this message translates to:
  /// **'Afro'**
  String get hairstyleAfro;

  /// No description provided for @colourEcru.
  ///
  /// In en, this message translates to:
  /// **'Ecru'**
  String get colourEcru;

  /// No description provided for @colourWhite.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get colourWhite;

  /// No description provided for @colourBlack.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get colourBlack;

  /// No description provided for @colourCamel.
  ///
  /// In en, this message translates to:
  /// **'Camel'**
  String get colourCamel;

  /// No description provided for @colourDenim.
  ///
  /// In en, this message translates to:
  /// **'Denim'**
  String get colourDenim;

  /// No description provided for @colourStone.
  ///
  /// In en, this message translates to:
  /// **'Stone'**
  String get colourStone;

  /// No description provided for @colourOlive.
  ///
  /// In en, this message translates to:
  /// **'Olive'**
  String get colourOlive;

  /// No description provided for @colourNavy.
  ///
  /// In en, this message translates to:
  /// **'Navy'**
  String get colourNavy;

  /// No description provided for @colourSand.
  ///
  /// In en, this message translates to:
  /// **'Sand'**
  String get colourSand;

  /// No description provided for @colourSage.
  ///
  /// In en, this message translates to:
  /// **'Sage'**
  String get colourSage;

  /// No description provided for @colourRust.
  ///
  /// In en, this message translates to:
  /// **'Rust'**
  String get colourRust;

  /// No description provided for @colourBlush.
  ///
  /// In en, this message translates to:
  /// **'Blush'**
  String get colourBlush;

  /// No description provided for @colourCocoa.
  ///
  /// In en, this message translates to:
  /// **'Cocoa'**
  String get colourCocoa;

  /// No description provided for @colourSilver.
  ///
  /// In en, this message translates to:
  /// **'Silver'**
  String get colourSilver;

  /// No description provided for @colourGold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get colourGold;

  /// No description provided for @colourAmber.
  ///
  /// In en, this message translates to:
  /// **'Amber'**
  String get colourAmber;

  /// No description provided for @colourCharcoal.
  ///
  /// In en, this message translates to:
  /// **'Charcoal'**
  String get colourCharcoal;

  /// No description provided for @colourTerracotta.
  ///
  /// In en, this message translates to:
  /// **'Terracotta'**
  String get colourTerracotta;

  /// No description provided for @colourEmerald.
  ///
  /// In en, this message translates to:
  /// **'Emerald'**
  String get colourEmerald;

  /// No description provided for @colourBurgundy.
  ///
  /// In en, this message translates to:
  /// **'Burgundy'**
  String get colourBurgundy;

  /// No description provided for @colourLilac.
  ///
  /// In en, this message translates to:
  /// **'Lilac'**
  String get colourLilac;

  /// No description provided for @colourIvory.
  ///
  /// In en, this message translates to:
  /// **'Ivory'**
  String get colourIvory;

  /// No description provided for @styleMinimal.
  ///
  /// In en, this message translates to:
  /// **'Minimal'**
  String get styleMinimal;

  /// No description provided for @styleClassic.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get styleClassic;

  /// No description provided for @styleSmartCasual.
  ///
  /// In en, this message translates to:
  /// **'Smart casual'**
  String get styleSmartCasual;

  /// No description provided for @styleStreetwear.
  ///
  /// In en, this message translates to:
  /// **'Streetwear'**
  String get styleStreetwear;

  /// No description provided for @styleModest.
  ///
  /// In en, this message translates to:
  /// **'Modest'**
  String get styleModest;

  /// No description provided for @styleAthleisure.
  ///
  /// In en, this message translates to:
  /// **'Athleisure'**
  String get styleAthleisure;

  /// No description provided for @styleBoho.
  ///
  /// In en, this message translates to:
  /// **'Boho'**
  String get styleBoho;

  /// No description provided for @slotJacket.
  ///
  /// In en, this message translates to:
  /// **'Jackets'**
  String get slotJacket;

  /// No description provided for @slotAccessory.
  ///
  /// In en, this message translates to:
  /// **'Accessories'**
  String get slotAccessory;

  /// No description provided for @commonLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get commonLoading;

  /// No description provided for @siteMaintenanceTitle.
  ///
  /// In en, this message translates to:
  /// **'We\'ll be right back'**
  String get siteMaintenanceTitle;

  /// No description provided for @siteMaintenanceBody.
  ///
  /// In en, this message translates to:
  /// **'OnePress is being updated. Please try again in a little while.'**
  String get siteMaintenanceBody;

  /// No description provided for @siteCookieText.
  ///
  /// In en, this message translates to:
  /// **'OnePress uses your browser\'s storage to remember your settings and to count visits without personal data.'**
  String get siteCookieText;

  /// No description provided for @siteCookieOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get siteCookieOk;

  /// No description provided for @siteCookieMore.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get siteCookieMore;

  /// No description provided for @siteNewsletterTitle.
  ///
  /// In en, this message translates to:
  /// **'Deals in your inbox'**
  String get siteNewsletterTitle;

  /// No description provided for @siteNewsletterBody.
  ///
  /// In en, this message translates to:
  /// **'Price drops and new coupons, about once a week. Unsubscribe any time.'**
  String get siteNewsletterBody;

  /// No description provided for @siteNewsletterButton.
  ///
  /// In en, this message translates to:
  /// **'Subscribe'**
  String get siteNewsletterButton;

  /// No description provided for @siteNewsletterConsent.
  ///
  /// In en, this message translates to:
  /// **'I agree to receive emails from OnePress and have read the privacy notice.'**
  String get siteNewsletterConsent;

  /// No description provided for @siteNewsletterThanks.
  ///
  /// In en, this message translates to:
  /// **'Thanks! You\'re subscribed.'**
  String get siteNewsletterThanks;

  /// No description provided for @siteNewsletterNeedConsent.
  ///
  /// In en, this message translates to:
  /// **'Please tick the box to agree first.'**
  String get siteNewsletterNeedConsent;

  /// No description provided for @siteContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Send us a message'**
  String get siteContactTitle;

  /// No description provided for @siteContactName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get siteContactName;

  /// No description provided for @siteContactSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get siteContactSubject;

  /// No description provided for @siteContactMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get siteContactMessage;

  /// No description provided for @siteContactSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get siteContactSend;

  /// No description provided for @siteContactSent.
  ///
  /// In en, this message translates to:
  /// **'Thanks! We\'ll answer by email.'**
  String get siteContactSent;

  /// No description provided for @siteContactNeedMessage.
  ///
  /// In en, this message translates to:
  /// **'Please write a message.'**
  String get siteContactNeedMessage;

  /// No description provided for @siteSendFailed.
  ///
  /// In en, this message translates to:
  /// **'That didn\'t work. Please try again.'**
  String get siteSendFailed;

  /// No description provided for @siteCouponsTitle.
  ///
  /// In en, this message translates to:
  /// **'Coupons and deals'**
  String get siteCouponsTitle;

  /// No description provided for @siteCouponsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Codes and offers from the stores, checked by us.'**
  String get siteCouponsSubtitle;

  /// No description provided for @siteCouponCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get siteCouponCopy;

  /// No description provided for @siteCouponCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied'**
  String get siteCouponCopied;

  /// No description provided for @siteCouponEnds.
  ///
  /// In en, this message translates to:
  /// **'Ends {date}'**
  String siteCouponEnds(String date);

  /// No description provided for @siteCouponOpen.
  ///
  /// In en, this message translates to:
  /// **'Go to store'**
  String get siteCouponOpen;

  /// No description provided for @siteFeaturedTitle.
  ///
  /// In en, this message translates to:
  /// **'Our picks'**
  String get siteFeaturedTitle;

  /// No description provided for @siteFeaturedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Chosen by the OnePress team.'**
  String get siteFeaturedSubtitle;

  /// No description provided for @siteCampaignEndedTitle.
  ///
  /// In en, this message translates to:
  /// **'This campaign has ended'**
  String get siteCampaignEndedTitle;

  /// No description provided for @siteCampaignEndedBody.
  ///
  /// In en, this message translates to:
  /// **'Have a look at today\'s trending products instead.'**
  String get siteCampaignEndedBody;

  /// No description provided for @siteFaq.
  ///
  /// In en, this message translates to:
  /// **'FAQ'**
  String get siteFaq;

  /// No description provided for @countryPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Where do you live?'**
  String get countryPickerTitle;

  /// No description provided for @countryPickerBody.
  ///
  /// In en, this message translates to:
  /// **'We’ll show clothes that deliver to your country.'**
  String get countryPickerBody;

  /// No description provided for @countryButtonTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delivery country'**
  String get countryButtonTooltip;

  /// No description provided for @countryKenya.
  ///
  /// In en, this message translates to:
  /// **'Kenya'**
  String get countryKenya;

  /// No description provided for @countryDjibouti.
  ///
  /// In en, this message translates to:
  /// **'Djibouti'**
  String get countryDjibouti;

  /// No description provided for @countrySomalia.
  ///
  /// In en, this message translates to:
  /// **'Somalia'**
  String get countrySomalia;

  /// No description provided for @countrySomaliland.
  ///
  /// In en, this message translates to:
  /// **'Somaliland'**
  String get countrySomaliland;

  /// No description provided for @countryEthiopia.
  ///
  /// In en, this message translates to:
  /// **'Ethiopia'**
  String get countryEthiopia;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'fr', 'so', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
    case 'so':
      return AppLocalizationsSo();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
