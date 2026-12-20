// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get accountEyebrow => 'Compte';

  @override
  String get accountTitleDesktop => 'Compte et paramètres';

  @override
  String get accountTitle => 'Compte';

  @override
  String get accountGuestName => 'Invité';

  @override
  String get accountShopperName => 'Client';

  @override
  String get accountBrowsingAsGuest => 'Navigation en tant qu’invité';

  @override
  String get accountYourStyle => 'Votre style';

  @override
  String get accountLogInOrCreate => 'Se connecter ou créer un compte';

  @override
  String get accountEditProfile => 'Modifier le profil';

  @override
  String get accountGroupAccount => 'Compte';

  @override
  String get accountPersonalDetails => 'Informations personnelles';

  @override
  String get accountLogInToAddDetails =>
      'Connectez-vous pour ajouter vos informations';

  @override
  String get accountPreferences => 'Préférences';

  @override
  String accountSizesSummary(String clothing, String shoe) {
    return 'Taille $clothing · Pointure EU $shoe';
  }

  @override
  String get accountPreferredStores => 'Boutiques préférées';

  @override
  String get accountGroupNotifications => 'Notifications';

  @override
  String get accountPriceDropAlerts => 'Alertes de baisse de prix';

  @override
  String get accountPriceDropAlertsSubtitle =>
      'Me prévenir quand mes articles enregistrés baissent';

  @override
  String get accountAlertsNeedEmail =>
      'Nous avons besoin d’une adresse pour vous envoyer vos alertes. Connectez-vous ou laissez votre e-mail, et nous vous préviendrons quand un article enregistré baisse de prix.';

  @override
  String get accountAlertsTurnOn => 'Activer les alertes';

  @override
  String get accountAlertsLogIn => 'Me connecter plutôt';

  @override
  String get accountPriceDropAlertsOn => 'Alertes de baisse de prix activées';

  @override
  String get accountPriceDropAlertsOff =>
      'Alertes de baisse de prix désactivées';

  @override
  String get accountGroupAppearance => 'Apparence';

  @override
  String get accountDarkMode => 'Mode sombre';

  @override
  String get accountDarkModeSubtitle => 'Plus reposant pour les yeux la nuit';

  @override
  String get accountLanguage => 'Langue';

  @override
  String get accountGroupSupport => 'Assistance';

  @override
  String get accountHelp => 'Aide';

  @override
  String get accountHelpSubtitle => 'Paiement, livraison et retours';

  @override
  String get accountContactUs => 'Nous contacter';

  @override
  String get accountContactUsSubtitle =>
      'Nous répondons sous deux jours ouvrés';

  @override
  String get accountAboutOnePress => 'À propos de OnePress';

  @override
  String get accountAboutSubtitle =>
      'Comment ça marche et comment nous sommes rémunérés';

  @override
  String get accountGroupLegal => 'Mentions légales';

  @override
  String get accountPrivacyPolicy => 'Politique de confidentialité';

  @override
  String get accountTermsOfUse => 'Conditions d’utilisation';

  @override
  String get accountAffiliateDisclosure => 'Divulgation d’affiliation';

  @override
  String get accountLogIn => 'Se connecter';

  @override
  String get accountLogOut => 'Se déconnecter';

  @override
  String get accountDetailsUpdated => 'Informations mises à jour';

  @override
  String get accountName => 'Nom';

  @override
  String get accountEmail => 'E-mail';

  @override
  String get accountSaveChanges => 'Enregistrer';

  @override
  String get accountSizesIntro =>
      'Nous présélectionnerons ces tailles sur les pages produit.';

  @override
  String get accountClothingSize => 'Taille de vêtements';

  @override
  String get accountShoeSize => 'Pointure (EU)';

  @override
  String get accountStoresIntro =>
      'Recherchez et comparez les prix dans ces boutiques. Gardez-en au moins une activée.';

  @override
  String get accountKeepOneStore => 'Gardez au moins une boutique activée.';

  @override
  String get accountFaqPayQuestion => 'Où dois-je payer ?';

  @override
  String get accountFaqPayAnswer =>
      'Sur le site de la boutique. OnePress trouve l’article et le meilleur prix, puis le bouton « Acheter sur … » ouvre Amazon.com.tr, Trendyol ou Shein pour finaliser l’achat.';

  @override
  String get accountFaqMoneyQuestion =>
      'Comment OnePress gagne-t-il de l’argent ?';

  @override
  String get accountFaqMoneyAnswer =>
      'Les boutiques peuvent nous verser une petite commission lorsque vous achetez via nos liens. Cela ne change jamais le prix que vous payez.';

  @override
  String get accountFaqAlertsQuestion =>
      'Comment fonctionnent les alertes de baisse de prix ?';

  @override
  String get accountFaqAlertsAnswer =>
      'Enregistrez un article avec le cœur. Si son prix baisse dans l’une des trois boutiques, nous vous préviendrons.';

  @override
  String get accountFaqReturnsQuestion => 'Retours et livraison';

  @override
  String get accountFaqReturnsAnswer =>
      'Chaque boutique gère sa propre livraison et ses retours. Consultez la politique de la boutique avant d’acheter.';

  @override
  String get loginErrorNameEmpty => 'Saisissez votre nom.';

  @override
  String get loginErrorEmailEmpty => 'Saisissez votre adresse e-mail.';

  @override
  String get loginErrorEmailInvalid =>
      'Cet e-mail ne semble pas correct. Vérifiez-le et réessayez.';

  @override
  String get loginErrorPasswordEmpty => 'Saisissez votre mot de passe.';

  @override
  String get loginErrorPasswordShort => 'Utilisez au moins 8 caractères.';

  @override
  String get authErrorWrongCredentials =>
      'Cet e-mail et ce mot de passe ne correspondent pas. Vérifiez-les et réessayez.';

  @override
  String get authErrorEmailInUse =>
      'Un compte existe déjà avec cet e-mail. Connectez-vous plutôt.';

  @override
  String get authErrorWeakPassword =>
      'Ce mot de passe est trop facile à deviner. Essayez-en un plus long.';

  @override
  String get authErrorTooManyRequests =>
      'Trop de tentatives. Patientez un instant, puis réessayez.';

  @override
  String get authErrorNetwork =>
      'Pas de connexion. Vérifiez votre connexion Internet et réessayez.';

  @override
  String get authErrorDisabled =>
      'Ce compte a été désactivé. Contactez l’assistance pour obtenir de l’aide.';

  @override
  String get authErrorUnknown => 'Un problème est survenu. Veuillez réessayer.';

  @override
  String get loginContinueWithGoogle => 'Continuer avec Google';

  @override
  String get authErrorGoogleUnavailable =>
      'La connexion avec Google n’est pas disponible pour le moment. Utilisez plutôt votre e-mail.';

  @override
  String loginWelcome(String name) {
    return 'Bienvenue, $name.';
  }

  @override
  String get loginHeroTitleSplit =>
      'Votre look complet,\nen une seule pression.';

  @override
  String get loginHeroBodySplit =>
      'Cherchez sur Amazon.com.tr, Trendyol et Shein au même endroit, habillez le modèle et achetez tout le look.';

  @override
  String get loginHeroTitle => 'Votre look complet, en une seule pression.';

  @override
  String get loginHeroBody =>
      'Amazon.com.tr, Trendyol et Shein au même endroit.';

  @override
  String get loginSwitchToLightMode => 'Passer en mode clair';

  @override
  String get loginSwitchToDarkMode => 'Passer en mode sombre';

  @override
  String get loginSkip => 'Passer';

  @override
  String get loginSkipForNow => 'Passer pour l’instant';

  @override
  String loginWelcomeNew(String name) {
    return 'Bienvenue sur OnePress, $name.';
  }

  @override
  String loginWelcomeBack(String name) {
    return 'Bon retour, $name.';
  }

  @override
  String get loginResetTitle => 'Réinitialiser votre mot de passe';

  @override
  String loginResetSent(String email) {
    return 'Lien de réinitialisation envoyé à $email.';
  }

  @override
  String get loginEyebrowNew => 'Nouveau sur OnePress';

  @override
  String get loginEyebrowWelcomeBack => 'Bon retour';

  @override
  String get loginTitleSignUp => 'Créez votre compte.';

  @override
  String get loginTitleLogIn => 'Connectez-vous à OnePress.';

  @override
  String get loginIntroSignUp =>
      'Enregistrez vos looks, recevez des alertes de baisse de prix et reprenez là où vous en étiez sur tous vos appareils.';

  @override
  String get loginIntroLogIn =>
      'Vos looks enregistrés et vos alertes de prix vous attendent.';

  @override
  String get loginName => 'Nom';

  @override
  String get loginNameHint => 'Comment devons-nous vous appeler ?';

  @override
  String get loginEmail => 'E-mail';

  @override
  String get loginEmailHint => 'vous@example.com';

  @override
  String get loginPassword => 'Mot de passe';

  @override
  String get loginPasswordHintNew => 'Au moins 8 caractères';

  @override
  String get loginPasswordHint => 'Votre mot de passe';

  @override
  String get loginTabLogIn => 'Connexion';

  @override
  String get loginTabSignUp => 'Créer un compte';

  @override
  String get loginForgotPassword => 'Mot de passe oublié ?';

  @override
  String get loginSubmitSignUp => 'Créer un compte';

  @override
  String get loginSubmitLogIn => 'Se connecter';

  @override
  String get loginContinueAsGuest => 'Continuer en tant qu’invité';

  @override
  String get loginLegalPrefix => 'En continuant, vous acceptez les ';

  @override
  String get loginLegalTerms => 'Conditions d’utilisation';

  @override
  String get loginLegalAnd => ' et la ';

  @override
  String get loginLegalPrivacy => 'Politique de confidentialité';

  @override
  String get loginLegalSuffix => ' de OnePress. ';

  @override
  String get loginLegalStoreSite =>
      'Chaque achat se fait sur le site de la boutique.';

  @override
  String get loginAdminLink => 'Connexion administrateur';

  @override
  String get loginResetIntro =>
      'Saisissez l’e-mail utilisé lors de votre inscription et nous vous enverrons un lien pour définir un nouveau mot de passe.';

  @override
  String get loginSendResetLink => 'Envoyer le lien';

  @override
  String get loginModelIllustration =>
      'Illustration d’un modèle portant un look complet';

  @override
  String get savedLoadErrorTitle =>
      'Impossible de charger vos articles enregistrés';

  @override
  String get savedLoadErrorMessage => 'Vérifiez votre connexion et réessayez.';

  @override
  String get savedTryAgain => 'Réessayer';

  @override
  String get savedEyebrow => 'Votre liste';

  @override
  String get savedTitle => 'Enregistrés';

  @override
  String savedItemsTab(int count) {
    return 'Articles ($count)';
  }

  @override
  String savedLooksTab(int count) {
    return 'Looks ($count)';
  }

  @override
  String get savedItemsEmptyTitle => 'Rien d’enregistré pour l’instant';

  @override
  String get savedItemsEmptyMessage =>
      'Touchez le cœur sur tout ce qui vous plaît. Nous le garderons ici et vous préviendrons quand le prix baissera.';

  @override
  String get savedStartBrowsing => 'Commencer à explorer';

  @override
  String savedPriceDropBanner(int count, String savings) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count articles ont baissé de prix. Vous économiseriez $savings en achetant maintenant.',
      one:
          '$count article a baissé de prix. Vous économiseriez $savings en achetant maintenant.',
    );
    return '$_temp0';
  }

  @override
  String savedItemsSummary(int count, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles · total le moins cher $total',
      one: '$count article · total le moins cher $total',
    );
    return '$_temp0';
  }

  @override
  String get savedCompare => 'Comparer';

  @override
  String savedRemoveItem(String title) {
    return 'Retirer $title des enregistrés';
  }

  @override
  String get savedRemovedToast => 'Retiré des enregistrés.';

  @override
  String get savedUndo => 'Annuler';

  @override
  String get savedLooksEmptyTitle => 'Aucun look enregistré pour l’instant';

  @override
  String get savedLooksEmptyMessage =>
      'Habillez le modèle dans le Créateur de tenues et touchez Enregistrer le look. Vos looks vous attendront ici.';

  @override
  String get savedOpenOutfitBuilder => 'Ouvrir le Créateur de tenues';

  @override
  String savedDeleteLook(String name) {
    return 'Supprimer $name';
  }

  @override
  String savedLookDeleted(String name) {
    return '$name supprimé.';
  }

  @override
  String savedLookFromStores(String stores) {
    return 'chez $stores';
  }

  @override
  String get savedOpenLook => 'Ouvrir le look';

  @override
  String get splashSemanticLabel => 'OnePress. Le shopping en une pression.';

  @override
  String get splashTagline => 'Le shopping en une pression.';

  @override
  String get notFoundTitle => 'Page introuvable';

  @override
  String get notFoundMessage =>
      'Le lien est peut-être ancien ou mal saisi. Recherchez ce que vous vouliez, ou repartez de la page d’accueil.';

  @override
  String get notFoundGoHome => 'Aller à l’accueil';

  @override
  String get notFoundSearchProducts => 'Rechercher des produits';

  @override
  String get admLoading => 'Chargement…';

  @override
  String get admErrorTitle => 'Une erreur s\'est produite';

  @override
  String get admErrorMessage =>
      'Impossible de charger ce contenu. Vérifiez votre connexion et réessayez.';

  @override
  String get admErrorDeniedTitle => 'Vous n\'avez pas accès';

  @override
  String get admErrorDeniedMessage =>
      'Votre rôle ne le permet pas. Demandez à un propriétaire si vous en avez besoin.';

  @override
  String admErrorWithDetail(String detail) {
    return 'Enregistrement impossible : $detail';
  }

  @override
  String get admCancel => 'Annuler';

  @override
  String get admDelete => 'Supprimer';

  @override
  String get admSaved => 'Enregistré';

  @override
  String get admMissing => 'manquant';

  @override
  String get admPickDate => 'Choisir une date';

  @override
  String get admClear => 'Effacer';

  @override
  String get admColumns => 'Colonnes';

  @override
  String get admDone => 'Terminé';

  @override
  String get admSearchTable => 'Rechercher…';

  @override
  String get admExportCsv => 'Exporter en CSV';

  @override
  String admSelectedCount(int count) {
    return '$count sélectionné(s)';
  }

  @override
  String get admClearSelection => 'Effacer la sélection';

  @override
  String get admEmptyTitle => 'Rien pour l\'instant';

  @override
  String get admEmptyMessage =>
      'Quand il y aura quelque chose à afficher, cela apparaîtra ici.';

  @override
  String admNoMatches(String query) {
    return 'Aucun résultat pour « $query ».';
  }

  @override
  String admPageRange(String from, String to, String total) {
    return '$from–$to sur $total';
  }

  @override
  String get admPrevPage => 'Page précédente';

  @override
  String get admNextPage => 'Page suivante';

  @override
  String get admPanelTitle => 'Admin';

  @override
  String get admNavOverview => 'Vue d\'ensemble';

  @override
  String get admNavDashboard => 'Tableau de bord';

  @override
  String get admNavReports => 'Rapports';

  @override
  String get admNavCatalog => 'Catalogue';

  @override
  String get admNavProducts => 'Produits';

  @override
  String get admNavCategories => 'Catégories';

  @override
  String get admNavCollections => 'Collections';

  @override
  String get admNavBrands => 'Marques';

  @override
  String get admNavContent => 'Contenu';

  @override
  String get admNavHome => 'Page d\'accueil';

  @override
  String get admNavPages => 'Pages';

  @override
  String get admNavSeo => 'SEO';

  @override
  String get admNavTranslations => 'Traductions';

  @override
  String get admNavMarketing => 'Marketing';

  @override
  String get admNavCoupons => 'Offres et codes promo';

  @override
  String get admNavCampaigns => 'Campagnes';

  @override
  String get admNavNewsletter => 'Newsletter';

  @override
  String get admNavNotifications => 'Notifications';

  @override
  String get admNavStoresGroup => 'Boutiques';

  @override
  String get admNavStores => 'Boutiques et synchro';

  @override
  String get admNavEarnings => 'Clics et revenus';

  @override
  String get admNavSyncLogs => 'Journaux de synchro';

  @override
  String get admNavPeople => 'Personnes';

  @override
  String get admNavUsers => 'Utilisateurs';

  @override
  String get admNavLogins => 'Historique des connexions';

  @override
  String get admNavSupport => 'Messages du support';

  @override
  String get admNavTeam => 'Équipe admin';

  @override
  String get admNavSystem => 'Système';

  @override
  String get admNavSettings => 'Paramètres';

  @override
  String get admNavAudit => 'Journal d\'audit';

  @override
  String get admExpandMenu => 'Déplier le menu';

  @override
  String get admCollapseMenu => 'Replier le menu';

  @override
  String get admOpenMenu => 'Ouvrir le menu';

  @override
  String get admSignedOutIdle =>
      'Vous avez été déconnecté après 30 minutes d\'inactivité.';

  @override
  String get admSearchProducts => 'Rechercher des produits…';

  @override
  String get admLanguage => 'Langue';

  @override
  String get admLightMode => 'Mode clair';

  @override
  String get admDarkMode => 'Mode sombre';

  @override
  String get admNotifications => 'Notifications';

  @override
  String get admNoNotifications =>
      'Rien ne requiert votre attention pour le moment.';

  @override
  String get admAlertNewMessage => 'Nouveau message au support';

  @override
  String get admAlertSyncError => 'Erreur de synchronisation';

  @override
  String get admProfileMenu => 'Votre compte';

  @override
  String get admTwoStep => 'Validation en deux étapes';

  @override
  String get admOpenShop => 'Ouvrir la boutique';

  @override
  String get admSignOut => 'Se déconnecter';

  @override
  String get admRoleOwner => 'Propriétaire';

  @override
  String get admRoleManager => 'Gestionnaire';

  @override
  String get admRoleEditor => 'Éditeur';

  @override
  String get admRoleSupport => 'Support';

  @override
  String get admRoleViewer => 'Lecteur';

  @override
  String get admLoginTitle => 'Connexion admin';

  @override
  String get admLoginSubtitle => 'Réservé à l\'équipe OnePress.';

  @override
  String get admLoginWrong =>
      'L\'e-mail et le mot de passe ne correspondent pas.';

  @override
  String get admLoginTooMany =>
      'Trop de tentatives. Réessayez dans 15 minutes.';

  @override
  String admLoginLockedUntil(String time) {
    return 'Ce compte est bloqué après trop de tentatives échouées. Réessayez après $time.';
  }

  @override
  String get admLoginNotAdmin => 'Ce compte n\'a pas d\'accès admin.';

  @override
  String get admLoginBadCode =>
      'Ce code est incorrect. Vérifiez votre application d\'authentification et réessayez.';

  @override
  String get admLoginNetwork =>
      'Pas de connexion. Vérifiez votre accès à Internet et réessayez.';

  @override
  String get admLoginUnknown => 'La connexion a échoué. Veuillez réessayer.';

  @override
  String get admLoginNeedMfa =>
      'Veuillez vous reconnecter avec votre code de validation en deux étapes.';

  @override
  String get admMfaEnterCode =>
      'Saisissez le code à 6 chiffres de votre application d\'authentification.';

  @override
  String get admMfaCode => 'Code à 6 chiffres';

  @override
  String get admMfaNoApp =>
      'Ce compte utilise une deuxième étape que ce panneau ne prend pas encore en charge. Demandez à un propriétaire de la réinitialiser.';

  @override
  String get admVerify => 'Vérifier';

  @override
  String get admEmail => 'E-mail';

  @override
  String get admPassword => 'Mot de passe';

  @override
  String get admSignIn => 'Se connecter';

  @override
  String get admMfaRequiredTitle => 'Configurer la validation en deux étapes';

  @override
  String get admMfaIntro =>
      'Les propriétaires et les gestionnaires se connectent avec un mot de passe et un code issu d\'une application d\'authentification (Google Authenticator, Microsoft Authenticator, 1Password…). La boutique reste protégée même si un mot de passe fuite.';

  @override
  String get admMfaStart => 'Afficher le QR code';

  @override
  String get admMfaScan =>
      'Scannez ce code avec votre application d\'authentification, puis saisissez le code à 6 chiffres qu\'elle affiche.';

  @override
  String get admMfaKeyInstead =>
      'Impossible de scanner ? Saisissez plutôt cette clé dans l\'application :';

  @override
  String get admMfaDone => 'La validation en deux étapes est activée';

  @override
  String get admMfaSignInAgain =>
      'Reconnectez-vous pour terminer : cette fois, le code vous sera demandé.';

  @override
  String get admMfaRecentLogin =>
      'Par sécurité, déconnectez-vous puis reconnectez-vous, et configurez aussitôt la validation en deux étapes.';

  @override
  String get admMfaNotEnabled =>
      'Les applications d\'authentification ne sont pas encore activées pour ce projet. Voir « Validation en deux étapes » dans le guide admin du README.';

  @override
  String get admCopy => 'Copier';

  @override
  String get admNotFoundTitle => 'Page introuvable';

  @override
  String get admNotFoundMessage =>
      'Cette page admin n\'existe pas. Choisissez-en une dans le menu.';

  @override
  String get admLast7Days => '7 derniers jours';

  @override
  String get admLast30Days => '30 derniers jours';

  @override
  String get admLast90Days => '90 derniers jours';

  @override
  String get admCustomRange => 'Période personnalisée…';

  @override
  String get admUnknown => 'Inconnu';

  @override
  String get admDevicePhone => 'Téléphone';

  @override
  String get admDeviceTablet => 'Tablette';

  @override
  String get admDeviceComputer => 'Ordinateur';

  @override
  String get admUnisex => 'Unisexe';

  @override
  String get admRefreshed => 'Chiffres mis à jour';

  @override
  String get admVisitorsNow => 'Visiteurs en ce moment';

  @override
  String get admVisitorsNowNote =>
      'Sur le site au cours des 5 dernières minutes';

  @override
  String get admVisitorsTodayWeekMonth => 'Visiteurs aujourd\'hui';

  @override
  String admWeekMonth(String week, String month) {
    return '7 jours : $week · 30 jours : $month';
  }

  @override
  String get admTotalUsers => 'Utilisateurs inscrits';

  @override
  String admNewThisWeek(String count) {
    return '$count nouveaux cette semaine';
  }

  @override
  String get admTotalProducts => 'Produits';

  @override
  String get admOutOfStock => 'En rupture de stock';

  @override
  String get admBuyClicks => 'Clics « Acheter en boutique » aujourd\'hui';

  @override
  String admLast7And30(String week, String month) {
    return '7 jours : $week · 30 jours : $month';
  }

  @override
  String get admEstimatedEarnings => 'Revenus estimés';

  @override
  String get admForSelectedRange => 'Pour les dates choisies';

  @override
  String get admLastPriceSync => 'Dernière synchro des prix';

  @override
  String get admNever => 'Jamais';

  @override
  String get admNoSyncErrors => 'Aucune erreur';

  @override
  String admSyncErrorsIn(String stores) {
    return 'Erreurs : $stores';
  }

  @override
  String get admDate => 'Date';

  @override
  String get admVisitors => 'Visiteurs';

  @override
  String get admSignups => 'Inscriptions';

  @override
  String get admSearches => 'Recherches';

  @override
  String get admSummary => 'Résumé';

  @override
  String get admMetric => 'Indicateur';

  @override
  String get admValue => 'Valeur';

  @override
  String get admClicksPerStore => 'Clics par boutique';

  @override
  String get admStore => 'Boutique';

  @override
  String get admTopProducts => 'Top 10 des produits cliqués';

  @override
  String get admProduct => 'Produit';

  @override
  String get admTopSearches => 'Recherches principales';

  @override
  String get admSearch => 'Recherche';

  @override
  String get admCount => 'Nombre';

  @override
  String get admDashboardSubtitle =>
      'L\'état de la boutique. Les chiffres sont mis à jour toutes les 30 minutes.';

  @override
  String get admRefresh => 'Actualiser';

  @override
  String get admExport => 'Exporter';

  @override
  String get admExportPdf => 'Exporter en PDF';

  @override
  String get admVisitorsAndSignups => 'Visiteurs et inscriptions';

  @override
  String get admNoDataYet => 'Pas encore de données pour ces dates.';

  @override
  String get admTopCategories => 'Catégories principales (par clics)';

  @override
  String get admVisitsByCountry => 'Visites par pays';

  @override
  String get admVisitsByDevice => 'Visites par appareil';

  @override
  String admAttnSyncErrors(String stores) {
    return 'La synchro des prix a échoué pour $stores';
  }

  @override
  String admAttnNoImages(String count) {
    return '$count produits n\'ont pas d\'image';
  }

  @override
  String admAttnNoTranslations(String count) {
    return '$count produits n\'ont pas toutes leurs traductions';
  }

  @override
  String admAttnBrokenLinks(String count) {
    return '$count liens de boutique semblent cassés';
  }

  @override
  String admAttnFeaturedOut(String count) {
    return '$count produits mis en avant sont en rupture partout';
  }

  @override
  String admAttnSupport(String count) {
    return '$count nouveaux messages au support';
  }

  @override
  String get admNeedsAttention => 'À traiter';

  @override
  String get admAllGood => 'Tout va bien';

  @override
  String get admNothingToFix => 'Rien à corriger pour le moment.';

  @override
  String get admAddProduct => 'Ajouter un produit';

  @override
  String get admApply => 'Appliquer';

  @override
  String get admBrand => 'Marque';

  @override
  String get admCategory => 'Catégorie';

  @override
  String get admDeleteDemo => 'Supprimer les produits démo';

  @override
  String admDeleteProductsTitle(int count) {
    return 'Supprimer $count produits ?';
  }

  @override
  String get admDeleteProductsMessage =>
      'Ils disparaissent immédiatement de la boutique. Cette action est irréversible.';

  @override
  String get admDeleted => 'Supprimé';

  @override
  String get admDemo => 'Démo';

  @override
  String get admDraft => 'Brouillon';

  @override
  String get admDuplicateFinder => 'Trouver les doublons';

  @override
  String get admFeatured => 'Mis en avant';

  @override
  String get admGender => 'Pour';

  @override
  String get admImage => 'Image';

  @override
  String get admImportCsv => 'Importer un CSV';

  @override
  String get admInStock => 'En stock';

  @override
  String get admLinkChecker => 'Vérifier les liens';

  @override
  String get admLowestPrice => 'Prix le plus bas';

  @override
  String get admMakeFeatured => 'Mettre en avant';

  @override
  String get admMissingData => 'Données manquantes';

  @override
  String get admMissingImage => 'Sans image';

  @override
  String get admMissingPrice => 'Sans prix';

  @override
  String get admMissingTranslation => 'Traduction manquante';

  @override
  String get admMoreTools => 'Plus d\'outils';

  @override
  String get admName => 'Nom';

  @override
  String get admNo => 'Non';

  @override
  String get admNoDemoProducts => 'Il n\'y a aucun produit démo.';

  @override
  String get admNoProductsMessage =>
      'Ajoutez votre premier produit ou importez un tableur.';

  @override
  String get admNoProductsTitle => 'Aucun produit pour l\'instant';

  @override
  String get admProductsSubtitle => 'Tout le catalogue, publiés et brouillons.';

  @override
  String get admPublish => 'Publier';

  @override
  String get admPublished => 'Publié';

  @override
  String admResultsFor(String query) {
    return 'Résultats pour « $query »';
  }

  @override
  String get admSetCategory => 'Définir la catégorie';

  @override
  String get admStatus => 'Statut';

  @override
  String get admStock => 'Stock';

  @override
  String get admStores => 'Boutiques';

  @override
  String get admSubcategory => 'Catégorie';

  @override
  String get admUnfeature => 'Retirer de la une';

  @override
  String get admUnpublish => 'Dépublier';

  @override
  String get admUpdated => 'Mis à jour';

  @override
  String get admYes => 'Oui';

  @override
  String get admAddPictureLink => 'Ajouter un lien d\'image';

  @override
  String get admAffiliateLink => 'Lien d\'affiliation';

  @override
  String get admBack => 'Retour';

  @override
  String get admBasics => 'Infos de base';

  @override
  String get admCantPublishYet => 'Pas prêt à être publié';

  @override
  String get admClose => 'Fermer';

  @override
  String get admColorHex => 'Couleur (hex)';

  @override
  String get admDeleteProductTitle => 'Supprimer ce produit ?';

  @override
  String get admDemoHelp =>
      'Produit d\'exemple pour les tests. « Supprimer les produits démo » les supprime tous en une fois.';

  @override
  String get admDemoProduct => 'Produit démo';

  @override
  String get admDescription => 'Description';

  @override
  String get admDraftSaved =>
      'Brouillon enregistré. Les clients ne le voient pas.';

  @override
  String get admFeaturedHelp =>
      'Affiché dans la rangée « À la une » de la page d\'accueil.';

  @override
  String get admGarmentType => 'Type de vêtement';

  @override
  String admLastChecked(String time) {
    return 'Prix vérifié pour la dernière fois : $time';
  }

  @override
  String get admLayer => 'Couche sur le mannequin';

  @override
  String get admLivePreview => 'Aperçu en direct';

  @override
  String get admMainPicture => 'Principale';

  @override
  String get admMerchandising => 'Merchandising';

  @override
  String get admMetaDescription => 'Méta-description';

  @override
  String get admMetaTitle => 'Méta-titre';

  @override
  String get admModelPreview => 'Le mannequin portant ce produit';

  @override
  String get admNeedCategory => 'Choisissez une catégorie.';

  @override
  String get admNeedLink => 'Chaque boutique avec un prix doit avoir son lien.';

  @override
  String get admNeedName => 'Donnez-lui un nom.';

  @override
  String get admNeedPrice => 'Ajoutez le prix d\'au moins une boutique.';

  @override
  String get admNewProduct => 'Nouveau produit';

  @override
  String get admNoPicturesYet => 'Aucune image pour l\'instant.';

  @override
  String get admNoPriceHistory =>
      'Les prix seront affichés ici en graphique après les premiers changements.';

  @override
  String get admOk => 'OK';

  @override
  String get admOldPriceTry => 'Ancien prix (₺)';

  @override
  String get admOutfitBuilder => 'Créateur de tenues';

  @override
  String get admOutfitHelp =>
      'Comment le mannequin dessiné porte cette pièce. Laissez vide pour les articles que le mannequin ne peut pas porter.';

  @override
  String get admPattern => 'Motif';

  @override
  String get admPictureLink => 'Lien de l\'image';

  @override
  String get admPictures => 'Images';

  @override
  String get admPicturesHelp =>
      'Faites glisser pour réordonner : la première image est la principale. Les images importées sont converties automatiquement en WebP.';

  @override
  String get admPreviewNeeds =>
      'L\'aperçu apparaît dès que le produit a une catégorie et un prix.';

  @override
  String get admPreviewPage => 'Aperçu de la page produit';

  @override
  String get admPriceHistory => 'Historique des prix';

  @override
  String get admPriceTry => 'Prix (₺)';

  @override
  String get admProductNotFound => 'Ce produit n\'existe plus.';

  @override
  String get admPublishedToast => 'Publié. Il est maintenant dans la boutique.';

  @override
  String get admRemove => 'Retirer';

  @override
  String get admSaveChanges => 'Enregistrer';

  @override
  String get admSaveDraft => 'Enregistrer le brouillon';

  @override
  String get admSeo => 'SEO';

  @override
  String get admShowOnModel => 'Afficher sur le mannequin';

  @override
  String get admShowOnModelHelp =>
      'Permet aux clients de l\'essayer dans le Créateur de tenues.';

  @override
  String get admSlug => 'Adresse (slug)';

  @override
  String get admSlugHelp =>
      'Mots en minuscules séparés par des tirets, par exemple chemise-lin-noire.';

  @override
  String admSoldAt(String store) {
    return 'Vendu chez $store';
  }

  @override
  String get admStoreOffers => 'Offres des boutiques';

  @override
  String get admTags => 'Tags';

  @override
  String get admTagsHelp => 'Séparez par des virgules : été, lin, bureau';

  @override
  String get admTrending => 'Tendance';

  @override
  String get admTrendingScore => 'Score de tendance';

  @override
  String get admTrendingScoreHelp =>
      'Plus il est élevé, plus le produit apparaît en tête des listes tendance.';

  @override
  String get admUnsaved => 'modifications non enregistrées';

  @override
  String get admUploadPictures => 'Importer des images';

  @override
  String get admUploaded => 'Importé';

  @override
  String get admImportNoName => 'sans nom';

  @override
  String admImportBadCategory(String value) {
    return 'catégorie inconnue « $value »';
  }

  @override
  String admImportBadPrice(String store, String value) {
    return 'le prix $store « $value » n\'est pas un nombre';
  }

  @override
  String admImportNoLink(String store) {
    return '$store a un prix mais pas de lien';
  }

  @override
  String get admImportNoPrice => 'aucun prix de boutique';

  @override
  String admImportBadColour(String value) {
    return 'la couleur « $value » n\'est pas un code hex comme #1E1E1E';
  }

  @override
  String admImportDone(int written, int skipped, int failed) {
    return '$written produits importés. $skipped déjà existants et $failed lignes avec des problèmes ont été ignorés.';
  }

  @override
  String get admRow => 'Ligne';

  @override
  String get admProblems => 'Problèmes';

  @override
  String get admImportTitle => 'Importer des produits depuis un CSV';

  @override
  String get admImportSubtitle =>
      'Ajoutez ou mettez à jour de nombreux produits d\'un coup depuis un tableur enregistré en CSV.';

  @override
  String get admImportStep1 => '1. Choisir le fichier';

  @override
  String get admChooseCsv => 'Choisir un fichier CSV';

  @override
  String admImportFileRows(String file, int count) {
    return '$file : $count lignes';
  }

  @override
  String get admImportTemplateHint =>
      'Partez de tool/seed/products-template.csv pour que toutes les colonnes correspondent automatiquement.';

  @override
  String get admImportStep2 => '2. Associer les colonnes';

  @override
  String get admNotInFile => 'absent du fichier';

  @override
  String get admImportStep3 => '3. Vérifier et importer';

  @override
  String get admImportPublish => 'Publier immédiatement';

  @override
  String get admImportPublishHelp =>
      'Désactivé : les produits arrivent en brouillon pour que vous les vérifiiez d\'abord.';

  @override
  String get admImportOverwrite => 'Mettre à jour les produits existants';

  @override
  String get admImportOverwriteHelp =>
      'Les lignes avec l\'id d\'un produit existant le modifient ; désactivé, elles sont ignorées.';

  @override
  String admReadyRows(int count) {
    return '$count prêtes';
  }

  @override
  String admProblemRows(int count) {
    return '$count avec des problèmes';
  }

  @override
  String admImportRows(int count) {
    return 'Importer $count produits';
  }

  @override
  String get admDownloadErrorReport => 'Télécharger le rapport d\'erreurs';

  @override
  String get admMergeTitle => 'Fusionner ces produits ?';

  @override
  String admMergeMessage(String name, int count) {
    return '« $name » garde ses informations et reçoit les offres et images des $count autres, qui sont ensuite supprimés.';
  }

  @override
  String get admMerge => 'Fusionner';

  @override
  String get admMerged => 'Fusionné';

  @override
  String get admDuplicatesSubtitle =>
      'Le même produit venant de boutiques différentes, listé deux fois. Gardez-en un et ses offres sont regroupées.';

  @override
  String get admHowAlike => 'Degré de ressemblance des noms';

  @override
  String get admNoDuplicates => 'Aucun doublon trouvé';

  @override
  String get admNoDuplicatesMessage =>
      'Baissez le curseur pour chercher des noms moins similaires.';

  @override
  String get admKeepThis => 'Garder celui-ci';

  @override
  String admLinksChecked(int checked, int broken, int blocked) {
    return '$checked liens vérifiés : $broken cassés, $blocked bloqués par la boutique.';
  }

  @override
  String get admLinkCheckerSubtitle =>
      'Ouvre chaque lien « Acheter en boutique » depuis notre serveur. « Bloqué » signifie que la boutique a refusé un robot, pas que le lien est faux.';

  @override
  String get admCheckAllLinks => 'Vérifier tous les liens';

  @override
  String get admNoLinkProblems => 'Aucun lien ici';

  @override
  String get admNoLinkProblemsMessage =>
      'Lancez une vérification ou choisissez un autre statut.';

  @override
  String get admLinkBroken => 'Cassé';

  @override
  String get admLinkBlocked => 'Bloqué';

  @override
  String get admLinkOk => 'Fonctionne';

  @override
  String get admHttpCode => 'Code';

  @override
  String get admLink => 'Lien';

  @override
  String get admChecked => 'Vérifié';

  @override
  String get admAdd => 'Ajouter';

  @override
  String get admDeleteItemTitle => 'Supprimer cet élément ?';

  @override
  String get admDeleteItemMessage =>
      'Il disparaît immédiatement de la boutique. Cette action est irréversible.';

  @override
  String admAddItem(String item) {
    return 'Ajouter : $item';
  }

  @override
  String admEditItem(String item) {
    return 'Modifier : $item';
  }

  @override
  String get admSave => 'Enregistrer';

  @override
  String get admUpload => 'Importer';

  @override
  String get admAny => 'Tous';

  @override
  String get admBrandsSubtitle => 'Les marques et leurs logos.';

  @override
  String get admByRules => 'Par règles';

  @override
  String get admCategoriesSubtitle =>
      'Faites glisser pour changer l\'ordre dans la boutique. Les noms changent dans les cinq langues à la fois.';

  @override
  String get admCategoryNames => 'Noms dans chaque langue';

  @override
  String get admChooseProducts => 'Choisir des produits';

  @override
  String get admCollection => 'collection';

  @override
  String get admCollectionsSubtitle =>
      'Sélections de produits pour la page d\'accueil, choisies à la main ou remplies par des règles.';

  @override
  String admDoneCount(int count) {
    return 'Terminé ($count)';
  }

  @override
  String get admFeaturedOnly => 'Produits mis en avant uniquement';

  @override
  String get admHidden => 'Masqué';

  @override
  String get admHideInShop => 'Masquer dans la boutique';

  @override
  String get admIcon => 'Icône';

  @override
  String get admLogo => 'Logo';

  @override
  String get admManual => 'Choisis à la main';

  @override
  String get admMaxPrice => 'Prix maximum (₺)';

  @override
  String get admMaxProducts => 'Nombre max. de produits';

  @override
  String get admMode => 'Mode de sélection des produits';

  @override
  String get admNeedTitle => 'Donnez-lui un titre.';

  @override
  String get admNoProductsChosen => 'Aucun produit choisi pour l\'instant.';

  @override
  String get admOnSaleOnly => 'En promotion uniquement';

  @override
  String get admOrder => 'Ordre';

  @override
  String get admProductMissing => 'N\'est plus dans le catalogue';

  @override
  String get admRulesHelp =>
      'Les produits qui remplissent toutes ces conditions, du moins cher au plus cher. La liste est mise à jour à chaque enregistrement.';

  @override
  String get admShowInShop => 'Afficher dans la boutique';

  @override
  String get admShowOnHome => 'Afficher sur la page d\'accueil';

  @override
  String get admShown => 'Affiché';

  @override
  String get admSubtitle => 'Sous-titre';

  @override
  String get admTag => 'Tag';

  @override
  String get admTitle => 'Titre';

  @override
  String get admWebsite => 'Site web';

  @override
  String get admAddBanner => 'Ajouter une bannière';

  @override
  String get admAddressSlug => 'Adresse web';

  @override
  String get admAddressSlugHelp =>
      'Lettres, chiffres et tirets. La page s\'ouvre à /c/ suivi de cette adresse. Elle ne pourra plus être modifiée.';

  @override
  String get admAllLanguages => 'Toutes les langues';

  @override
  String get admBanner => 'Bannière';

  @override
  String get admBanners => 'Bannières';

  @override
  String get admCampaign => 'campagne';

  @override
  String get admCampaignNeeds =>
      'Ajoutez une adresse web et un titre en anglais.';

  @override
  String get admCampaignsSubtitle =>
      'Pages d\'atterrissage avec leur propre bannière et leurs produits, affichées entre deux dates.';

  @override
  String get admCode => 'Code';

  @override
  String get admConsentDate => 'Accepté le';

  @override
  String get admCoupon => 'code promo';

  @override
  String get admCouponNeedsCode => 'Ajoutez un code ou un lien.';

  @override
  String get admCouponShownHelp =>
      'Les codes promo expirés sont masqués automatiquement dans la boutique.';

  @override
  String get admCouponsSubtitle =>
      'Codes de réduction et offres des boutiques. Ils se masquent après la date de fin.';

  @override
  String get admDefaultOutfit => 'Tenue du mannequin';

  @override
  String get admDefaultOutfitHelp =>
      'Ce que porte le mannequin quand quelqu\'un ouvre le Créateur de tenues pour la première fois. Choisissez un article par couche.';

  @override
  String get admDefaultOutfitHelpLabel => 'Produits';

  @override
  String get admDeleteSubscribersMessage =>
      'Leur inscription et leur preuve de consentement seront supprimées définitivement. Pour arrêter les e-mails tout en gardant la trace, désabonnez-les plutôt.';

  @override
  String admDeleteSubscribersTitle(int count) {
    return 'Supprimer $count abonnés ?';
  }

  @override
  String get admDownloadSitemap => 'Télécharger sitemap.xml';

  @override
  String get admDownloaded => 'Téléchargé';

  @override
  String get admEmailOn => 'E-mails activés';

  @override
  String get admEmailOnHelp =>
      'Nécessite l\'extension Trigger Email (voir le guide admin).';

  @override
  String get admEnds => 'Fin';

  @override
  String get admExpired => 'Expiré';

  @override
  String get admExpires => 'Expire le';

  @override
  String get admFaq => 'FAQ';

  @override
  String get admFeaturedProducts => 'Produits mis en avant';

  @override
  String get admFeaturedProductsHelp =>
      'Affichés dans cet ordre. Si vide, les produits marqués « Mis en avant » sont affichés.';

  @override
  String get admHeroBody => 'Texte';

  @override
  String get admHeroEyebrow => 'Petite ligne au-dessus du titre';

  @override
  String get admHeroMobileTitle => 'Titre sur téléphone';

  @override
  String get admHeroTexts => 'Haut de la page';

  @override
  String get admHeroTitle => 'Titre';

  @override
  String get admHomeSubtitle =>
      'Ce que les visiteurs voient en premier. Les modifications apparaissent dans la boutique dès l\'enregistrement.';

  @override
  String get admLanguages => 'Langues';

  @override
  String get admLive => 'En ligne';

  @override
  String get admMaxPerDay => 'Nombre max. de messages par personne et par jour';

  @override
  String get admMessageBody => 'Message';

  @override
  String get admMessageTitle => 'Titre';

  @override
  String get admMinDropPercent => 'Baisse de prix minimale pour notifier (%)';

  @override
  String admMissingLangs(String langs) {
    return 'Manquant : $langs';
  }

  @override
  String get admNewLast30 => 'Nouveaux sur 30 jours';

  @override
  String get admNewsletterSubtitle =>
      'Les personnes inscrites aux e-mails, avec la date de leur accord.';

  @override
  String get admNoBanners => 'Aucune bannière pour l\'instant.';

  @override
  String get admNoSubscribers => 'Aucun abonné';

  @override
  String get admNoSubscribersHelp =>
      'Les inscriptions via le formulaire newsletter de la boutique apparaîtront ici.';

  @override
  String get admNoteBackInStock => 'De retour en stock';

  @override
  String get admNotePriceDrop => 'Baisse de prix';

  @override
  String get admNoteWeekly => 'E-mail hebdo des bons plans';

  @override
  String get admNoteWelcome => 'Bienvenue à la newsletter';

  @override
  String get admNotificationsNotSent =>
      'L\'envoi de messages n\'est pas encore activé ; ces réglages et textes sont enregistrés pour le moment où il le sera.';

  @override
  String get admNotificationsSubtitle =>
      'Quand la boutique peut envoyer des messages, et le texte de chacun.';

  @override
  String get admPage => 'Page';

  @override
  String get admPageText => 'Texte de la page';

  @override
  String get admPageTextHelp =>
      'Laissez une ligne vide entre les paragraphes. Une ligne commençant par « ## » devient un titre ; sur la page FAQ, chaque titre est une question.';

  @override
  String get admPagesSubtitle =>
      'À propos, Contact, Confidentialité, Conditions, Déclaration d\'affiliation et FAQ. Une page publiée remplace le texte intégré.';

  @override
  String get admPickPage => 'Choisissez de quelle page il s\'agit.';

  @override
  String get admPublishedOnSite => 'Afficher ce texte dans la boutique';

  @override
  String get admPublishedOnSiteHelp =>
      'Désactivé : la boutique continue d\'afficher son texte intégré.';

  @override
  String get admPushOn => 'Notifications push activées';

  @override
  String get admScheduled => 'Programmé';

  @override
  String get admSectionBanners => 'Bannières';

  @override
  String get admSectionCoupons => 'Codes promo et offres';

  @override
  String get admSectionFeatured => 'À la une';

  @override
  String get admSectionForYou => 'Sélectionné pour vous';

  @override
  String get admSectionOrder => 'Sections et leur ordre';

  @override
  String get admSectionTrending => 'Tendances';

  @override
  String get admSendingRules => 'Règles d\'envoi';

  @override
  String get admSeoSubtitle =>
      'Comment la boutique apparaît dans les résultats de recherche et quand un lien est partagé.';

  @override
  String get admShareImage => 'Image de partage';

  @override
  String get admShareImageHelp =>
      'Affichée quand un lien vers la boutique est partagé. Taille idéale : 1200 × 630.';

  @override
  String get admSiteAddress => 'Adresse de la boutique';

  @override
  String get admSiteDescription =>
      'Description dans les résultats de recherche';

  @override
  String get admSiteTitle => 'Titre dans les résultats de recherche';

  @override
  String get admSitemap => 'Plan du site';

  @override
  String get admSitemapHelp =>
      'La liste de toutes les pages de la boutique pour les moteurs de recherche. Téléchargez-la et placez-la dans le dossier web, ou soumettez-la dans Google Search Console.';

  @override
  String get admSource => 'Source';

  @override
  String get admStarts => 'Début';

  @override
  String get admSubscribed => 'Abonné';

  @override
  String get admSubscribers => 'Abonnés';

  @override
  String get admTemplatePlaceholders =>
      'Vous pouvez les utiliser dans les messages ; ils sont remplacés à l\'envoi :';

  @override
  String get admUnsubscribe => 'Désabonner';

  @override
  String get admUnsubscribed => 'Désabonné';

  @override
  String get admApiKeys => 'Clés API des boutiques';

  @override
  String get admApiKeysAfter =>
      'Après avoir défini ou modifié une clé, redéployez les fonctions pour qu\'elles l\'utilisent :';

  @override
  String get admApiKeysHelp =>
      'Par sécurité, les clés API ne sont jamais affichées ni enregistrées dans ce panneau. Elles sont conservées dans le stockage secret de Firebase et seules les fonctions de mise à jour des prix peuvent les lire. Pour en définir une, exécutez la commande ci-dessous dans un terminal dans le dossier du projet, puis collez la clé quand elle est demandée.';

  @override
  String get admAverageOrder => 'Commande moyenne (₺)';

  @override
  String get admClicksPerDay => 'Clics vers les boutiques par jour';

  @override
  String get admClicksToStores => 'Clics vers les boutiques';

  @override
  String get admCommission => 'Commission';

  @override
  String get admCommissionRate => 'Taux de commission (0.05 = 5 %)';

  @override
  String get admConnected => 'Connecté';

  @override
  String get admConversionRate => 'Part des clics qui achètent (0.02 = 2 %)';

  @override
  String get admCopied => 'Copié';

  @override
  String get admDuration => 'Durée';

  @override
  String get admEarningsPerClick => 'Revenu par clic';

  @override
  String get admEarningsSubtitle =>
      'Ce que rapportent les liens vers les boutiques. L\'estimation vient des clics ; les chiffres déclarés viennent des rapports partenaires des boutiques que vous importez.';

  @override
  String get admEdit => 'Modifier';

  @override
  String get admErrors => 'Erreurs';

  @override
  String get admEstimateNumbers => 'Chiffres pour l\'estimation';

  @override
  String get admEstimateNumbersHelp =>
      'Utilisés uniquement pour estimer les revenus à partir des clics. Ajustez-les quand les vrais rapports arrivent.';

  @override
  String admEstimateSummary(
    String conversion,
    String order,
    String commission,
  ) {
    return '$conversion des clics achètent · commande moyenne $order · commission $commission';
  }

  @override
  String get admEstimatedByStore => 'Revenus estimés par boutique';

  @override
  String get admEstimatedNote => 'Estimation à partir des clics';

  @override
  String get admFailed => 'Échec';

  @override
  String get admImportFormatHelp =>
      'Importez un CSV depuis le panneau partenaire de la boutique avec les colonnes date, store, orders, sales et commission (les noms de colonnes en turc fonctionnent aussi). Importer à nouveau le même jour et la même boutique remplace les données.';

  @override
  String get admImportNothing =>
      'Aucune ligne exploitable. Vérifiez que le fichier contient des colonnes date, store et commission.';

  @override
  String get admImportReport => 'Importer un rapport';

  @override
  String get admImportRowsMessage =>
      'Chaque ligne est enregistrée comme les revenus de cette boutique pour ce jour.';

  @override
  String admImportRowsTitle(int count) {
    return 'Importer $count lignes ?';
  }

  @override
  String admImportSkipped(int count) {
    return '$count lignes seront ignorées car la date, la boutique ou la commission manque.';
  }

  @override
  String admImported(int count) {
    return '$count lignes importées';
  }

  @override
  String get admLastSync => 'Dernière synchro';

  @override
  String get admLastSyncFailed => 'La dernière synchro a échoué';

  @override
  String get admNoReportsHelp =>
      'Importez un rapport de commissions depuis le panneau partenaire de la boutique pour voir ici les revenus réels.';

  @override
  String get admNoReportsYet => 'Aucun rapport pour l\'instant';

  @override
  String get admNoSyncs => 'Aucune synchro pour l\'instant';

  @override
  String get admNoSyncsHelp =>
      'Les mises à jour des prix sont programmées ; chaque exécution sera listée ici.';

  @override
  String get admNotConnected => 'Non connecté';

  @override
  String get admNotConnectedHelp =>
      'Les prix de cette boutique ne sont pas encore mis à jour automatiquement. Sa connexion nécessite les clés API de la boutique (voir ci-dessous) et l\'accord du programme partenaire.';

  @override
  String get admNotSet => 'Non défini';

  @override
  String get admOrders => 'Commandes';

  @override
  String admOrdersCount(int count) {
    return '$count commandes';
  }

  @override
  String get admReportedEarnings => 'Revenus déclarés';

  @override
  String get admReportedEntries => 'Rapports importés';

  @override
  String get admResult => 'Résultat';

  @override
  String get admRetry => 'Relancer';

  @override
  String get admSales => 'Ventes';

  @override
  String admSeconds(String value) {
    return '$value s';
  }

  @override
  String get admStoresSubtitle =>
      'Les boutiques vers lesquelles OnePress renvoie : connexion, mises à jour des prix et suivi.';

  @override
  String get admSucceeded => 'Réussi';

  @override
  String get admSyncAll => 'Synchroniser toutes les boutiques';

  @override
  String get admSyncDone => 'Prix mis à jour';

  @override
  String get admSyncNow => 'Synchroniser';

  @override
  String get admSyncSubtitle =>
      'Chaque mise à jour des prix, programmée ou lancée à la main.';

  @override
  String get admTime => 'Heure';

  @override
  String get admTrackingCode => 'Code de suivi';

  @override
  String get admTrackingCodeHelp =>
      'Ajouté à la fin de chaque lien vers cette boutique, pour que les achats soient attribués à OnePress. Écrivez-le exactement tel qu\'il est ajouté, par exemple &tag=yourname-21. Ce n\'est pas un secret. Seuls les propriétaires peuvent le modifier.';

  @override
  String get admTrigger => 'Lancé par';

  @override
  String get admTriggerManual => 'À la main';

  @override
  String get admTriggerSchedule => 'Programmation';

  @override
  String get admAccount => 'Compte';

  @override
  String get admActive => 'Actif';

  @override
  String get admActiveThisWeek => 'Connectés cette semaine';

  @override
  String get admAddNote => 'Ajouter une note';

  @override
  String get admAddNoteHint => 'Seule l\'équipe voit cette note.';

  @override
  String get admAdminPanel => 'Panneau admin';

  @override
  String get admCantChangeOwnRole =>
      'Vous ne pouvez pas changer votre propre rôle. Demandez à un autre propriétaire.';

  @override
  String get admCountry => 'Pays';

  @override
  String get admDeleteAccount => 'Supprimer le compte';

  @override
  String get admDeleteAccountMessage =>
      'Le compte, les articles enregistrés, les tenues et le profil sont supprimés définitivement. Exportez d\'abord les données si la personne en a demandé une copie. Cette action est irréversible.';

  @override
  String get admDeleteAccountTitle => 'Supprimer ce compte ?';

  @override
  String get admDevice => 'Appareil';

  @override
  String get admDisableAccount => 'Désactiver le compte';

  @override
  String get admDisableMessage =>
      'La personne est déconnectée partout et ne peut plus se connecter tant que le compte n\'est pas réactivé. Rien n\'est supprimé.';

  @override
  String get admDisableTitle => 'Désactiver ce compte ?';

  @override
  String get admDisabled => 'Désactivé';

  @override
  String get admEmailNotVerified => 'E-mail non vérifié';

  @override
  String get admEmailVerified => 'E-mail vérifié';

  @override
  String get admEnableAccount => 'Activer le compte';

  @override
  String get admExportData => 'Exporter les données (KVKK)';

  @override
  String admFailedSignIns(int count) {
    return 'Connexions échouées ($count aujourd\'hui)';
  }

  @override
  String get admFavorites => 'Favoris';

  @override
  String get admInvite => 'Inviter';

  @override
  String get admInviteAdmin => 'Inviter un admin';

  @override
  String get admInviteHelp =>
      'Si la personne n\'a pas encore de compte, un compte sans mot de passe est créé. Vous recevez un lien à lui transmettre pour qu\'elle choisisse son propre mot de passe ; personne d\'autre ne le voit jamais. Les propriétaires et les gestionnaires doivent configurer la connexion en deux étapes.';

  @override
  String admInviteLinkHelp(String email) {
    return 'Envoyez vous-même ce lien à $email (par exemple par e-mail). Il permet de choisir un mot de passe et ne fonctionne qu\'une fois. La personne peut aussi utiliser « Mot de passe oublié » sur la page de connexion.';
  }

  @override
  String get admInviteLinkTitle => 'Lien pour choisir un mot de passe';

  @override
  String get admInvited => 'Invité';

  @override
  String get admInvitedOn => 'Invité le';

  @override
  String get admJoined => 'Inscrit le';

  @override
  String get admLastSignIn => 'Dernière connexion';

  @override
  String get admLoadMore => 'Charger plus';

  @override
  String get admLoginsSubtitle =>
      'Qui s\'est connecté, depuis quel type d\'appareil et quel pays. Après 5 échecs de connexion admin en 15 minutes, le compte est bloqué pendant 15 minutes.';

  @override
  String get admMfaRule =>
      'Les propriétaires et les gestionnaires doivent se connecter avec un code issu d\'une application d\'authentification (connexion en deux étapes).';

  @override
  String get admNeverSignedIn => 'Jamais connecté';

  @override
  String get admNoFailures => 'Aucune connexion échouée';

  @override
  String get admNoFailuresHelp =>
      'Les échecs de connexion admin seront listés ici.';

  @override
  String get admNoSignIns => 'Aucune connexion pour l\'instant';

  @override
  String get admNoSignInsHelp =>
      'Les connexions à la boutique et à ce panneau seront listées ici.';

  @override
  String get admNoUsers => 'Aucun compte';

  @override
  String get admNoUsersHelp =>
      'Les comptes créés dans la boutique apparaîtront ici.';

  @override
  String get admNotSubscribed => 'Non abonné';

  @override
  String admPasswordResetMessage(String email) {
    return 'Firebase enverra à $email un lien pour choisir un nouveau mot de passe. Vous ne voyez ni ne définissez jamais son mot de passe.';
  }

  @override
  String get admPasswordResetSent => 'E-mail de réinitialisation envoyé';

  @override
  String get admProfile => 'Profil';

  @override
  String get admReason => 'Motif';

  @override
  String get admRecentSignIns => 'Connexions récentes';

  @override
  String get admRemoveFromTeam => 'Retirer de l\'équipe';

  @override
  String get admRemoveFromTeamMessage =>
      'La personne perd immédiatement l\'accès au panneau admin. Son compte boutique est conservé.';

  @override
  String get admRemoveFromTeamTitle => 'Retirer de l\'équipe ?';

  @override
  String get admRemoved => 'Retiré';

  @override
  String get admRole => 'Rôle';

  @override
  String get admRoleEditorHelp =>
      'Produits, catégories, contenu, marketing et traductions.';

  @override
  String get admRoleManagerHelp =>
      'Tout, sauf l\'équipe admin et les paramètres.';

  @override
  String get admRoleOwnerHelp =>
      'Tout, y compris l\'équipe admin, les paramètres et les sauvegardes.';

  @override
  String get admRoleSupportHelp =>
      'Messages du support ; peut consulter les utilisateurs et les connexions sans les modifier.';

  @override
  String get admRoleViewerHelp =>
      'Peut consulter tout ce qui est autorisé, sans rien modifier.';

  @override
  String get admRolesExplained => 'Ce que chaque rôle peut faire';

  @override
  String get admSavedItems => 'Articles enregistrés';

  @override
  String get admSavedLooks => 'Tenues enregistrées';

  @override
  String get admSendPasswordReset => 'Envoyer une réinitialisation';

  @override
  String get admShop => 'Boutique';

  @override
  String get admSignInMethod => 'Se connecte avec';

  @override
  String get admSignIns => 'Connexions';

  @override
  String get admTeamMembers => 'Membres de l\'équipe';

  @override
  String get admTeamNotes => 'Notes de l\'équipe';

  @override
  String get admTeamNotesHelp =>
      'Notes privées sur ce client, par exemple issues d\'un échange avec le support. Le client ne les voit jamais.';

  @override
  String get admTeamSubtitle =>
      'Les personnes qui peuvent ouvrir ce panneau et ce qu\'elles peuvent faire.';

  @override
  String get admUnlock => 'Débloquer';

  @override
  String get admUnlockAccount => 'Débloquer un compte';

  @override
  String get admUnlockHelp =>
      'Saisissez l\'e-mail du compte bloqué. Les blocages prennent aussi fin d\'eux-mêmes après 15 minutes.';

  @override
  String get admUnlocked => 'Débloqué';

  @override
  String get admUserId => 'ID utilisateur';

  @override
  String get admUsersSubtitle =>
      'Comptes de la boutique. Ouvrez-en un pour voir les détails, le désactiver, réinitialiser le mot de passe ou exporter ses données.';

  @override
  String get admUsersTotal => 'Comptes';

  @override
  String get admWhere => 'Où';

  @override
  String get admYou => 'vous';

  @override
  String get admNewInSevenDays => 'Nouveaux sur 7 jours';

  @override
  String get admAll => 'Tous';

  @override
  String get admAssignedTo => 'Attribué à';

  @override
  String get admAssignedToMe => 'Attribués à moi';

  @override
  String get admHistory => 'Historique';

  @override
  String get admHistoryAssigned => 'a attribué';

  @override
  String get admHistoryReplied => 'a ouvert une réponse';

  @override
  String admHistoryStatus(String status) {
    return 'statut : $status';
  }

  @override
  String get admMarkDone => 'Marquer comme traité';

  @override
  String get admNoMessages => 'Aucun message';

  @override
  String get admNoMessagesHelp =>
      'Les messages envoyés via le formulaire de contact de la boutique apparaissent ici.';

  @override
  String get admNoSubject => '(sans objet)';

  @override
  String get admNotDone => 'Non traité';

  @override
  String get admPickMessage => 'Choisissez un message';

  @override
  String get admPickMessageHelp =>
      'Sélectionnez un message à gauche pour le lire et y répondre.';

  @override
  String get admReplyByEmail => 'Répondre par e-mail';

  @override
  String get admReplyHelp =>
      'Ouvre votre application e-mail avec l\'adresse préremplie. Votre réponse part de votre propre boîte mail.';

  @override
  String get admSearchMessages => 'Rechercher des messages';

  @override
  String get admSignedInShopper => 'client connecté';

  @override
  String get admStatusDone => 'Traité';

  @override
  String get admStatusNew => 'Nouveau';

  @override
  String get admStatusOpen => 'En cours';

  @override
  String get admSupportSubtitle =>
      'Les messages du formulaire de contact. La boutique n\'a pas d\'avis, il n\'y a donc rien à modérer.';

  @override
  String admBuiltInText(String text) {
    return 'Intégré : $text';
  }

  @override
  String get admChanged => 'Modifié';

  @override
  String get admChangedTexts => 'Textes modifiés';

  @override
  String get admImportNoChanges =>
      'Le fichier ne contient aucune modification par rapport aux textes actuels.';

  @override
  String get admImportTextsMessage =>
      'Les textes modifiés sont mis en ligne immédiatement dans la boutique.';

  @override
  String admImportTextsTitle(int count) {
    return 'Modifier $count textes ?';
  }

  @override
  String admKeepPlaceholders(String list) {
    return 'Gardez ces mots exactement, avec leurs accolades ; la boutique les remplit : $list';
  }

  @override
  String get admKey => 'Clé du texte';

  @override
  String get admMissingLabel => 'Manquant';

  @override
  String get admMissingTexts => 'Traductions manquantes';

  @override
  String admPlaceholderMissing(String langs) {
    return 'Non enregistré : un paramètre manque en $langs.';
  }

  @override
  String get admResetToBuiltIn => 'Rétablir le texte intégré';

  @override
  String get admShow => 'Afficher';

  @override
  String get admTextReadOnly =>
      'Ce texte varie selon un nombre (formes du pluriel), il ne peut donc être modifié que dans le code de l\'application.';

  @override
  String get admTexts => 'Textes';

  @override
  String get admTranslationsCsvHelp =>
      'Exporter en CSV donne une ligne par texte avec les colonnes key, en, tr, ar, fr, so. Modifiez-le (par exemple dans un tableur), puis utilisez Importer un CSV ; seules les cellules modifiées sont enregistrées.';

  @override
  String get admTranslationsSubtitle =>
      'Tous les textes de la boutique en cinq langues. Les modifications enregistrées apparaissent immédiatement dans la boutique, sans nouvelle version.';

  @override
  String get admAfter => 'Après';

  @override
  String get admArea => 'Zone';

  @override
  String get admAuditSubtitle =>
      'Chaque modification faite dans ce panneau : qui, quoi, avant et après, quand et depuis quel pays. Personne ne peut modifier ni supprimer ces entrées.';

  @override
  String get admBackupBucket => 'Bucket de sauvegarde';

  @override
  String get admBackupBucketHelp =>
      'Un bucket Cloud Storage dans le même projet. Laissez vide pour utiliser le nom par défaut affiché.';

  @override
  String get admBackupNow => 'Sauvegarder maintenant';

  @override
  String get admBackupStarted =>
      'Sauvegarde lancée. Elle prend quelques minutes.';

  @override
  String get admBackups => 'Sauvegardes';

  @override
  String admBackupsUnavailable(String bucket) {
    return 'Le bucket de sauvegarde $bucket n\'est pas encore lisible. Créez-le d\'abord (voir le guide admin).';
  }

  @override
  String get admBefore => 'Avant';

  @override
  String get admChange => 'Modification';

  @override
  String admChangedFields(String fields) {
    return 'Modifié : $fields';
  }

  @override
  String get admCheck => 'Vérifier';

  @override
  String get admConsoleFirestore => 'Utilisation de la base de données';

  @override
  String get admConsoleFunctions => 'Journaux des fonctions';

  @override
  String get admConsoleUsage => 'Utilisation et facturation';

  @override
  String get admContactEmail => 'E-mail de contact';

  @override
  String get admCookieBannerOn => 'Afficher l\'avis sur les cookies';

  @override
  String get admCookieBannerText => 'Texte de l\'avis sur les cookies';

  @override
  String get admCookiesKvkk => 'Cookies et KVKK';

  @override
  String get admCreated => 'Créé';

  @override
  String get admCurrencyNote =>
      'Les prix sont affichés en livres turques (₺, TRY), formatés selon la langue de chaque visiteur.';

  @override
  String get admDailyBackups => 'Sauvegardes quotidiennes';

  @override
  String get admDailyBackupsHelp =>
      'Chaque nuit, toute la base de données est copiée dans le bucket de sauvegarde.';

  @override
  String get admDeletedKind => 'Supprimé';

  @override
  String get admEmailAndBackups => 'E-mail hebdomadaire et sauvegardes';

  @override
  String get admFavicon => 'Icône de l\'onglet du navigateur';

  @override
  String get admGeneral => 'Général';

  @override
  String get admHealthBackup => 'Dernière sauvegarde';

  @override
  String get admHealthMissing => 'aucune pour l\'instant';

  @override
  String get admHealthStats => 'Statistiques quotidiennes (hier)';

  @override
  String get admHealthSync => 'Dernière mise à jour des prix';

  @override
  String get admInstagram => 'Lien Instagram';

  @override
  String get admItem => 'Élément';

  @override
  String get admKvkkHelp =>
      'Affiché sur la page Confidentialité et à côté des formulaires d\'inscription et de newsletter. Faites-le vérifier par un avocat.';

  @override
  String get admKvkkText => 'Avis KVKK (aydınlatma metni)';

  @override
  String get admMaintenance => 'Mode maintenance';

  @override
  String get admMaintenanceHelp =>
      'Les visiteurs ne voient que le message ci-dessous. Le panneau admin continue de fonctionner.';

  @override
  String get admMaintenanceMessage => 'Message pendant la maintenance';

  @override
  String get admMaintenanceOn => 'Boutique en maintenance';

  @override
  String get admNoAudit => 'Aucune modification pour l\'instant';

  @override
  String get admNoAuditHelp =>
      'Les modifications faites dans le panneau admin seront listées ici.';

  @override
  String get admNoBackups => 'Aucune sauvegarde pour l\'instant.';

  @override
  String get admRestoreHelp =>
      'La restauration remplace les données actuelles par la sauvegarde, ne le faites donc qu\'en cas de besoin. Dans un terminal avec Google Cloud CLI, exécutez la commande ci-dessous avec l\'adresse de la sauvegarde tirée de la liste.';

  @override
  String get admRestoreTitle => 'Comment restaurer une sauvegarde';

  @override
  String get admSettingsSubtitle =>
      'Paramètres de toute la boutique. Seuls les propriétaires peuvent les modifier.';

  @override
  String get admSiteName => 'Nom de la boutique';

  @override
  String get admSystem => 'Système';

  @override
  String get admSystemHealth => 'État du système';

  @override
  String get admTagline => 'Description courte';

  @override
  String get admWeeklyEmail => 'E-mail récapitulatif hebdomadaire';

  @override
  String get admWeeklyEmailHelp =>
      'Chaque lundi : visiteurs, clics, revenus estimés et nouvelles inscriptions. Nécessite l\'extension Trigger Email.';

  @override
  String get admWeeklyEmailTo => 'Envoyer à';

  @override
  String get admWho => 'Qui';

  @override
  String get admCatalogSnapshot => 'Catalogue le dernier jour';

  @override
  String get admClickCountries => 'Clics par pays';

  @override
  String get admClicksAndEarnings => 'Clics et revenus estimés par jour';

  @override
  String get admClicksByCategory => 'Clics par catégorie';

  @override
  String get admClicksByStore => 'Clics par boutique';

  @override
  String get admCountries => 'Pays';

  @override
  String get admDevices => 'Appareils';

  @override
  String get admMeasure => 'Mesure';

  @override
  String get admMostClickedProducts => 'Produits les plus cliqués';

  @override
  String get admNoResultSearches => 'Recherches sans résultat';

  @override
  String get admProductsPerStore => 'Produits par boutique';

  @override
  String get admReportClicks => 'Clics et revenus';

  @override
  String get admReportTraffic => 'Trafic';

  @override
  String get admReportsNote =>
      'Les rapports utilisent les totaux quotidiens, calculés chaque nuit (heure d\'Istanbul) et quand vous appuyez sur Actualiser dans le tableau de bord. Les visiteurs non connectés sont comptés sans données personnelles.';

  @override
  String get admReportsSubtitle =>
      'Choisissez un rapport et une période, puis exportez-le en CSV ou en PDF.';

  @override
  String get admSearchTerm => 'Recherche';

  @override
  String get admSearchesPerDay => 'Recherches par jour';

  @override
  String get admSignupsPerDay => 'Inscriptions par jour';

  @override
  String get admVisitorsPerDay => 'Visiteurs par jour';

  @override
  String get admSkipSignIn => 'Passer la connexion';

  @override
  String get admSkipSignInNote =>
      'Aperçu sur cet ordinateur uniquement, avec des données d\'exemple. Le site en ligne demande toujours de se connecter.';

  @override
  String get admImportProducts => 'Importer des produits';

  @override
  String get admImportProductsDone => 'Nouveaux produits AliExpress ajoutés';

  @override
  String get admImportProductsHelp =>
      'Ajoute les meilleures ventes AliExpress pour le Kenya, Djibouti, la Somalie et l\'Éthiopie, en dollars américains, et met les prix à jour. S\'exécute tout seul chaque nuit sur GitHub ; ce bouton l\'ouvre là-bas, où « Run workflow » le lance tout de suite. Les produits déjà dans la boutique gardent vos modifications.';

  @override
  String get admLoginResetNeedEmail =>
      'Saisissez d’abord votre e-mail ci-dessus, puis appuyez sur « Mot de passe oublié ? ».';

  @override
  String admLoginResetSent(String email) {
    return 'Si $email a un compte admin, nous lui avons envoyé un lien pour choisir un mot de passe. Vérifiez la boîte de réception et les spams.';
  }

  @override
  String get admLoginCreate => 'Créer un compte admin';

  @override
  String get admLoginCreateIntro =>
      'Choisissez l’e-mail et le mot de passe de connexion. Un propriétaire doit donner l’accès au compte avant qu’il puisse entrer dans l’admin.';

  @override
  String get admLoginConfirmPassword => 'Répétez le mot de passe';

  @override
  String get admLoginCreateButton => 'Créer le compte';

  @override
  String get admLoginBackToSignIn => 'Retour à la connexion';

  @override
  String get admLoginPasswordShort =>
      'Le mot de passe doit contenir au moins 8 caractères.';

  @override
  String get admLoginPasswordMismatch =>
      'Les deux mots de passe ne sont pas identiques.';

  @override
  String get admLoginEmailInUse =>
      'Cet e-mail a déjà un compte. Revenez à la connexion et appuyez sur « Mot de passe oublié ? » pour lui choisir un mot de passe.';

  @override
  String get admLoginEmailInvalid => 'Saisissez une adresse e-mail valide.';

  @override
  String get admLoginNotAdminHint =>
      'Un propriétaire doit donner l’accès à ce compte. Ensuite, déconnectez-vous puis reconnectez-vous.';

  @override
  String get navHome => 'Accueil';

  @override
  String get navSearch => 'Rechercher';

  @override
  String get navOutfit => 'Tenue';

  @override
  String get navSaved => 'Favoris';

  @override
  String get navAccount => 'Compte';

  @override
  String get navOutfitBuilder => 'Créateur de tenue';

  @override
  String get navMainNavigation => 'Navigation principale';

  @override
  String get navAll => 'Tout';

  @override
  String navSubcategorySemantic(String section, String subcategory) {
    return '$section : $subcategory';
  }

  @override
  String get navHomeLink => 'Accueil OnePress';

  @override
  String get navCompare => 'Comparer';

  @override
  String get navAbout => 'À propos';

  @override
  String get navContact => 'Contact';

  @override
  String get navAffiliateDisclosure => 'Divulgation d’affiliation';

  @override
  String get navPrivacyPolicy => 'Politique de confidentialité';

  @override
  String get navTermsOfUse => 'Conditions d’utilisation';

  @override
  String get navFooterTagline =>
      'Vos achats en un clic. Cherchez sur Amazon.com.tr, Trendyol et Shein en même temps, habillez le modèle et achetez la tenue complète.';

  @override
  String get navFooterShop => 'Boutique';

  @override
  String get navFooterTools => 'Outils';

  @override
  String get navFooterStores => 'Magasins';

  @override
  String get navFooterCompany => 'Société';

  @override
  String navFooterCommission(String amazonDisclosure) {
    return 'OnePress peut percevoir une commission lorsque vous achetez via les liens de ce site. $amazonDisclosure';
  }

  @override
  String get titleHome =>
      'OnePress | Comparez Amazon.com.tr, Trendyol et Shein';

  @override
  String get titleProduct => 'Produit';

  @override
  String titleQuery(String query) {
    return '« $query »';
  }

  @override
  String titleSubcategoryInCategory(String subcategory, String category) {
    return '$subcategory · $category';
  }

  @override
  String titleShopCategory(String category) {
    return 'Acheter : $category';
  }

  @override
  String get titleLogIn => 'Connexion';

  @override
  String get titleComparePrices => 'Comparer les prix';

  @override
  String get titleDesignSystem => 'Système de design';

  @override
  String get titleNotFound => 'Page introuvable';

  @override
  String get homePriceDrops => 'Baisses de prix';

  @override
  String homePriceDropsNew(int count) {
    return 'Baisses de prix, $count nouvelles';
  }

  @override
  String get homeTrendingTitle => 'Tendances du moment';

  @override
  String get homeTrendingSubtitle => 'Ce que les gens achètent cette semaine';

  @override
  String homeTrendingInCategory(String category) {
    return 'Tendances : $category';
  }

  @override
  String get homeSeeAll => 'Tout voir';

  @override
  String homeNothingTrending(String category) {
    return 'Aucune tendance dans $category pour l’instant.';
  }

  @override
  String get homeNothingTrendingYet => 'Aucune tendance pour l’instant.';

  @override
  String get homeForYouTitle => 'Pour vous';

  @override
  String get homeForYouSubtitle => 'Sélectionné dans les trois magasins';

  @override
  String homeMoreInCategory(String category) {
    return 'Plus dans $category';
  }

  @override
  String homeLookPieces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pièces',
      one: '$count pièce',
    );
    return '$_temp0';
  }

  @override
  String homeLookStores(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count magasins',
      one: '$count magasin',
    );
    return '$_temp0';
  }

  @override
  String get homeHeroEyebrow => 'Le créateur de tenue';

  @override
  String get homeHeroTitle => 'Votre look complet, en un clic.';

  @override
  String get homeHeroBody =>
      'Cherchez sur Amazon.com.tr, Trendyol et Shein en même temps. Touchez des vêtements pour habiller le modèle, puis achetez chaque pièce au magasin le moins cher.';

  @override
  String get homeDressTheModel => 'Habiller le modèle';

  @override
  String get homeBrowseTrending => 'Voir les tendances';

  @override
  String get homePricesFrom => 'Prix de';

  @override
  String get homeBuyTheLook => 'Acheter le look';

  @override
  String homeBuyTheLookSemantic(String summary, String price) {
    return 'Acheter le look, $summary, $price';
  }

  @override
  String get homeOnTheModel => 'Sur le modèle';

  @override
  String get homeTotal => 'Total';

  @override
  String get homeMobileHeroTitle => 'Habillez le modèle. Achetez tout le look.';

  @override
  String get homeTryIt => 'Essayer';

  @override
  String homeCollectionSemantic(String title, String subtitle) {
    return 'Collection $title. $subtitle';
  }

  @override
  String get homeShopTheEdit => 'Voir la sélection';

  @override
  String get homeNoPriceDrops => 'Aucune baisse de prix pour le moment.';

  @override
  String homePriceDropSemantic(String product, String price, String oldPrice) {
    return '$product, maintenant $price, avant $oldPrice';
  }

  @override
  String searchAllOf(String name) {
    return 'Tout $name';
  }

  @override
  String searchBestSellersIn(String place) {
    return 'Meilleures ventes : $place';
  }

  @override
  String get searchBestSellersSubtitle =>
      'Ce que les clients achètent le plus dans les trois magasins';

  @override
  String searchPlaceSubcategory(String category, String subcategory) {
    return '$category $subcategory';
  }

  @override
  String searchTitleQuery(String query) {
    return '« $query »';
  }

  @override
  String searchTitleQueryIn(String query, String place) {
    return '« $query » dans $place';
  }

  @override
  String get searchTitleAll => 'Chercher dans les trois magasins';

  @override
  String get searchSearching =>
      'Recherche sur Amazon.com.tr, Trendyol et Shein…';

  @override
  String searchSummaryBrowse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count produits',
      one: '$count produit',
    );
    return '$_temp0 d’Amazon.com.tr, Trendyol et Shein, tendances en premier.';
  }

  @override
  String searchSummaryBrowseIn(int count, String place) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count produits',
      one: '$count produit',
    );
    return '$_temp0 dans $place d’Amazon.com.tr, Trendyol et Shein, tendances en premier.';
  }

  @override
  String searchSummaryResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count résultats',
      one: '$count résultat',
    );
    return '$_temp0 sur Amazon.com.tr, Trendyol et Shein.';
  }

  @override
  String searchSummaryResultsIn(int count, String place) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count résultats',
      one: '$count résultat',
    );
    return '$_temp0 dans $place sur Amazon.com.tr, Trendyol et Shein.';
  }

  @override
  String get searchEyebrowShop => 'Boutique';

  @override
  String get searchRecent => 'Recherches récentes';

  @override
  String get searchClear => 'Effacer';

  @override
  String get searchClearRecent => 'Effacer les recherches récentes';

  @override
  String searchAgain(String query) {
    return 'Rechercher $query à nouveau';
  }

  @override
  String get searchPopular => 'Recherches populaires';

  @override
  String searchCategoryChip(String name) {
    return 'Catégorie $name';
  }

  @override
  String searchSubcategoryChip(String name) {
    return 'Sous-catégorie $name';
  }

  @override
  String searchStoreChip(String name) {
    return 'Magasin $name';
  }

  @override
  String get searchOnSale => 'En promo';

  @override
  String get searchFilters => 'Filtres';

  @override
  String searchFiltersCount(int count) {
    return 'Filtres ($count)';
  }

  @override
  String get searchClearAll => 'Tout effacer';

  @override
  String get searchNoMatchTitle => 'Aucun résultat pour ces filtres';

  @override
  String searchNoResultsTitle(String query) {
    return 'Aucun résultat pour « $query »';
  }

  @override
  String get searchNoMatchMessage =>
      'Retirez un filtre pour voir plus d’articles des trois magasins.';

  @override
  String get searchNoResultsMessage =>
      'Vérifiez l’orthographe ou essayez un mot plus général comme « chemise » ou « sac ».';

  @override
  String get searchClearFilters => 'Effacer les filtres';

  @override
  String get searchBrowseEverything => 'Tout parcourir';

  @override
  String get searchSortBy => 'Trier par';

  @override
  String get searchFilterCategory => 'Catégorie';

  @override
  String get searchFilterDeals => 'Bons plans';

  @override
  String get searchFilterOnSale => 'En promo ou prix en baisse';

  @override
  String searchOptionResults(String label, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count résultats',
      one: '$count résultat',
    );
    return '$label, $_temp0';
  }

  @override
  String get searchNoResultsButton => 'Aucun résultat';

  @override
  String searchShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count résultats',
      one: '$count résultat',
    );
    return 'Afficher $_temp0';
  }

  @override
  String get searchSort => 'Trier';

  @override
  String searchSortValue(String sort) {
    return 'Tri : $sort';
  }

  @override
  String searchSortBySemantic(String sort) {
    return 'Trier par, $sort';
  }

  @override
  String get searchTermJeans => 'Jeans';

  @override
  String get searchTermDresses => 'Robes';

  @override
  String get searchTermSneakers => 'Baskets';

  @override
  String get searchTermOvershirt => 'Surchemise';

  @override
  String get searchTermEarbuds => 'Écouteurs';

  @override
  String get searchTermAirFryer => 'Friteuse sans huile';

  @override
  String get searchLoadErrorTitle => 'Impossible de charger les produits';

  @override
  String get searchLoadErrorMessage => 'Vérifiez votre connexion et réessayez.';

  @override
  String get searchShowMore => 'Afficher plus';

  @override
  String get searchLoadMoreError => 'Impossible de charger plus de produits.';

  @override
  String searchShowingOf(int shown, int total) {
    return '$shown sur $total affichés';
  }

  @override
  String get searchFilterGender => 'Genre';

  @override
  String infoLastUpdated(String date) {
    return 'Dernière mise à jour : $date';
  }

  @override
  String get infoBack => 'Retour';

  @override
  String get infoAboutEyebrow => 'À propos';

  @override
  String get infoAboutTitle => 'Le shopping en un clic';

  @override
  String get infoAboutIntro =>
      'OnePress réunit Amazon.com.tr, Trendyol et Shein dans une seule recherche : comparez les prix en livres turques et composez une tenue complète sans ouvrir trois applis.';

  @override
  String get infoAboutWhatHeading => 'Ce que nous faisons';

  @override
  String get infoAboutWhatBody =>
      'Lancez une seule recherche et voyez côte à côte les produits correspondants des trois boutiques. Habillez le mannequin dans le Créateur de tenues pour voir comment les pièces s’accordent, puis achetez chacune dans la boutique qui la vend.';

  @override
  String get infoAboutNotHeading => 'Ce que nous ne faisons pas';

  @override
  String get infoAboutNotBody =>
      'OnePress n’est pas une boutique. Nous n’encaissons aucun paiement, ne gardons pas de stock et n’expédions aucune commande. Lorsque vous achetez, vous payez sur le site de la boutique, qui gère le paiement, la livraison et les retours.';

  @override
  String get infoAboutPaidHeading => 'Comment nous sommes rémunérés';

  @override
  String get infoAboutPaidBody =>
      'Certains liens vers les boutiques sont des liens d’affiliation. Si vous achetez après en avoir suivi un, la boutique peut nous verser une petite commission. Cela ne change jamais le prix que vous payez, ni la boutique que nous affichons en premier.';

  @override
  String get infoAboutTurkeyHeading => 'Basé en Turquie';

  @override
  String get infoAboutTurkeyBody =>
      'OnePress est basé en Turquie et effectue ses recherches sur le site turc de chaque boutique. Les prix sont affichés en livres turques (₺).';

  @override
  String get infoAboutFounderHeading => 'Un fondateur, un seul geste';

  @override
  String get infoAboutFounderBody1 =>
      'OnePress, c’est l’œuvre de Saad, notre fondateur et PDG : un jeune entrepreneur diplômé en génie informatique, parti d’une idée simple. Faire ses achats devrait tenir en un seul geste, pas en dix onglets.';

  @override
  String get infoAboutFounderBody2 =>
      'Il ne se contente pas de diriger l’entreprise, il la code. Développeur full-stack, Saad construit les deux côtés de OnePress : le backend qui garde chaque produit et chaque prix à jour en coulisses, et le frontend sur lequel vous appuyez en ce moment.';

  @override
  String get infoContactEyebrow => 'Contact';

  @override
  String get infoContactTitle => 'Nous contacter';

  @override
  String get infoContactIntro =>
      'Une question, un avis ou une idée de partenariat ? Écrivez-nous : une personne vous répondra sous deux jours ouvrés.';

  @override
  String get infoContactOrderHeading => 'À propos d’une commande';

  @override
  String get infoContactOrderBody =>
      'Les commandes sont passées auprès de la boutique, pas auprès de OnePress : c’est donc la boutique qui pourra vous aider le plus vite pour le paiement, la livraison, les tailles et les retours. Cherchez le lien d’aide ou de contact sur son site.';

  @override
  String get infoContactDataHeading => 'Vos données';

  @override
  String get infoContactDataBody =>
      'Pour savoir quelles données nous détenons sur vous ou les faire supprimer, écrivez-nous depuis l’adresse de votre compte OnePress.';

  @override
  String get infoContactEmailUs => 'Nous écrire';

  @override
  String get infoContactCopyAddress => 'Copier l’adresse';

  @override
  String get infoContactCopied => 'Adresse e-mail copiée';

  @override
  String get infoPrivacyEyebrow => 'Politique de confidentialité';

  @override
  String get infoPrivacyTitle => 'Votre vie privée';

  @override
  String get infoPrivacyIntro =>
      'Cette politique explique quelles informations OnePress conserve sur vous, où elles sont conservées et ce qui se passe lorsque vous suivez un lien vers une boutique.';

  @override
  String get infoPrivacyKeepHeading => 'Ce que nous conservons';

  @override
  String get infoPrivacyKeepBody =>
      'Pour mémoriser vos choix d’une visite à l’autre, OnePress enregistre :';

  @override
  String get infoPrivacyKeepAccount =>
      'Votre nom et votre e-mail, si vous créez un compte.';

  @override
  String get infoPrivacyKeepItems =>
      'Les articles que vous enregistrez, les looks que vous créez et vos recherches récentes.';

  @override
  String get infoPrivacyKeepSettings =>
      'Vos réglages, comme le mode sombre, les tailles, les boutiques préférées et les alertes de baisse de prix.';

  @override
  String get infoPrivacyWhereHeading => 'Où elles sont conservées';

  @override
  String get infoPrivacyWhereBody =>
      'Ces informations sont enregistrées dans votre navigateur ou sur votre appareil. Effacer les données du navigateur ou de l’appli les supprime toutes ; la déconnexion supprime votre connexion. Nous ne les vendons pas et ne les partageons pas avec des annonceurs.';

  @override
  String get infoPrivacyLinksHeading => 'Liens vers les boutiques';

  @override
  String get infoPrivacyLinksBody =>
      'Lorsque vous ouvrez un produit sur Amazon.com.tr, Trendyol ou Shein, vous quittez OnePress. La boutique peut déposer ses propres cookies, dont un cookie d’affiliation lui indiquant que vous venez de OnePress. La suite relève de la politique de confidentialité de cette boutique.';

  @override
  String get infoPrivacyChoicesHeading => 'Vos choix';

  @override
  String infoPrivacyChoicesBody(String email) {
    return 'Vous pouvez utiliser OnePress en tant qu’invité, sans compte. Vous pouvez nous demander quelles données nous détenons sur vous, ou nous demander de les supprimer, en écrivant à $email.';
  }

  @override
  String get infoPrivacyChangesHeading => 'Modifications';

  @override
  String get infoPrivacyChangesBody =>
      'Si cette politique change, nous mettrons à jour la date en haut de cette page.';

  @override
  String get infoTermsEyebrow => 'Conditions d’utilisation';

  @override
  String get infoTermsTitle => 'Conditions d’utilisation';

  @override
  String get infoTermsIntro =>
      'En utilisant OnePress, vous acceptez ces conditions. Merci de les lire avec notre Politique de confidentialité.';

  @override
  String get infoTermsServiceHeading => 'Notre service';

  @override
  String get infoTermsServiceBody =>
      'OnePress vous aide à trouver et comparer des produits vendus par Amazon.com.tr, Trendyol et Shein. Nous ne sommes le vendeur d’aucun produit et ne sommes pas partie à votre achat.';

  @override
  String get infoTermsPricesHeading => 'Prix et stock';

  @override
  String get infoTermsPricesBody =>
      'Nous affichons les prix et la disponibilité tels que nous les avons vus pour la dernière fois. Les boutiques les modifient souvent : ce sont le prix et le stock indiqués sur le site de la boutique au moment du paiement qui s’appliquent.';

  @override
  String get infoTermsBuyingHeading => 'Acheter auprès d’une boutique';

  @override
  String get infoTermsBuyingBody =>
      'Le paiement, la livraison, les retours, les remboursements et les garanties sont gérés par la boutique où vous achetez, selon ses propres conditions.';

  @override
  String get infoTermsAccountHeading => 'Votre compte';

  @override
  String get infoTermsAccountBody =>
      'Gardez vos identifiants confidentiels. Vous êtes responsable de l’activité de votre compte. Vous pouvez cesser d’utiliser OnePress à tout moment.';

  @override
  String get infoTermsFairUseHeading => 'Usage loyal';

  @override
  String get infoTermsFairUseBody =>
      'N’utilisez pas OnePress de façon abusive, par exemple en copiant le catalogue en masse, en perturbant le site ou en l’utilisant à des fins illégales.';

  @override
  String get infoTermsLiabilityHeading => 'Responsabilité';

  @override
  String get infoTermsLiabilityBody =>
      'OnePress est fourni en l’état. Nous nous efforçons de le garder exact et disponible, sans pouvoir garantir qu’il le sera toujours. Nous ne sommes pas responsables des produits, commandes ou services fournis par les boutiques.';

  @override
  String get infoTermsContactHeading => 'Contact';

  @override
  String infoTermsContactBody(String email) {
    return 'Questions sur ces conditions : $email.';
  }

  @override
  String get infoAffiliateEyebrow => 'Divulgation d’affiliation';

  @override
  String get infoAffiliateTitle => 'Comment OnePress est rémunéré';

  @override
  String get infoAffiliateIntro =>
      'OnePress est gratuit. Nous sommes rémunérés grâce à des liens d’affiliation, et nous voulons que vous sachiez exactement comment cela fonctionne.';

  @override
  String get infoAffiliateLinksHeading => 'Liens d’affiliation';

  @override
  String get infoAffiliateLinksBody =>
      'De nombreux boutons « Acheter sur … » et liens vers les boutiques sur OnePress sont des liens d’affiliation. Si vous en suivez un et achetez quelque chose, la boutique peut nous verser une commission. Vous payez le même prix dans tous les cas.';

  @override
  String get infoAffiliateAmazonHeading => 'Partenaires Amazon';

  @override
  String get infoAffiliateAmazonBody =>
      'En tant que Partenaire Amazon, nous réalisons un bénéfice sur les achats remplissant les conditions requises.';

  @override
  String get infoAffiliateOtherHeading => 'Autres boutiques';

  @override
  String get infoAffiliateOtherBody =>
      'OnePress peut aussi participer aux programmes d’affiliation de Trendyol et Shein, ou de réseaux qui travaillent avec eux.';

  @override
  String get infoAffiliateFairHeading => 'Des résultats qui restent équitables';

  @override
  String get infoAffiliateFairBody =>
      'Les commissions ne changent jamais les produits que nous affichons ni l’ordre des prix. L’offre la moins chère est indiquée comme meilleur prix, quelle que soit la boutique d’où elle vient.';

  @override
  String get outfitPieceUnavailable =>
      'Cette pièce n’est plus disponible à l’essayage.';

  @override
  String get outfitLookCleared => 'Look effacé';

  @override
  String get outfitUndo => 'Annuler';

  @override
  String outfitLookSaved(String name) {
    return '$name enregistré';
  }

  @override
  String outfitLookAlreadySaved(String name) {
    return '$name est déjà enregistré';
  }

  @override
  String get outfitView => 'Voir';

  @override
  String outfitLookName(int number) {
    return 'Look $number';
  }

  @override
  String get outfitLoadErrorTitle => 'Impossible de charger la garde-robe';

  @override
  String get outfitLoadErrorMessage => 'Vérifiez votre connexion et réessayez.';

  @override
  String get outfitTryAgain => 'Réessayer';

  @override
  String get outfitDressTheModel => 'Habillez le modèle.';

  @override
  String get outfitShuffle => 'Look aléatoire';

  @override
  String get outfitClear => 'Effacer le look';

  @override
  String get outfitBuilderTitle => 'Créateur de tenue';

  @override
  String get outfitIntro =>
      'Touchez un haut, un bas et des chaussures pour les essayer. Chaque pièce est au prix du magasin le moins cher, pour que le look complet coûte le moins possible.';

  @override
  String get outfitOnTheModel => 'Sur le modèle';

  @override
  String get outfitNothingOnYet => 'Rien pour l’instant';

  @override
  String get outfitWholeLook => 'Look complet';

  @override
  String get outfitBuyTheLook => 'Acheter le look';

  @override
  String get outfitTapAPiece => 'Touchez une pièce ci-dessous';

  @override
  String get outfitNoneOn => 'Aucune';

  @override
  String outfitWearing(String title) {
    return 'Porte $title';
  }

  @override
  String get outfitAddTop => 'Ajouter un haut ou une robe';

  @override
  String get outfitAddBottom => 'Ajouter un bas';

  @override
  String get outfitAddShoes => 'Ajouter des chaussures';

  @override
  String get outfitListSeparator => ', ';

  @override
  String outfitListAnd(String items, String last) {
    return '$items et $last';
  }

  @override
  String outfitPieceTileOn(String title, String price, String store) {
    return '$title, $price sur $store, sur le modèle, touchez pour retirer';
  }

  @override
  String outfitPieceTileOff(String title, String price, String store) {
    return '$title, $price sur $store, touchez pour essayer';
  }

  @override
  String get outfitSale => 'Promo';

  @override
  String get outfitYourLook => 'Votre look';

  @override
  String get outfitNothingOnModel => 'Rien sur le modèle pour l’instant.';

  @override
  String outfitSaves(String amount) {
    return 'Économie de $amount';
  }

  @override
  String outfitEachPieceFrom(String stores) {
    return 'Chaque pièce vient de son magasin le moins cher : $stores.';
  }

  @override
  String get outfitSaved => 'Enregistré';

  @override
  String get outfitSaveLook => 'Enregistrer le look';

  @override
  String outfitPieceRowSemantics(String title, String price, String store) {
    return '$title, $price sur $store. Ouvrir les détails';
  }

  @override
  String outfitTakeOff(String title) {
    return 'Retirer $title';
  }

  @override
  String outfitPieceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pièces',
      one: '$count pièce',
    );
    return '$_temp0';
  }

  @override
  String outfitStoreCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count magasins',
      one: '$count magasin',
    );
    return '$_temp0';
  }

  @override
  String get outfitBuySheetIntro =>
      'Chaque pièce s’ouvre sur le magasin le moins cher. Vous payez sur leur site.';

  @override
  String outfitBuyPieceSemantics(String title, String store) {
    return 'Acheter $title sur $store, s’ouvre dans un nouvel onglet';
  }

  @override
  String get outfitPhotoDress => 'Robe';

  @override
  String get outfitPhotoTop => 'Haut';

  @override
  String get outfitPhotoBottom => 'Bas';

  @override
  String get outfitPhotoShoes => 'Chaussures';

  @override
  String get outfitNoTopYet => 'Pas encore de haut';

  @override
  String get outfitNoBottomYet => 'Pas encore de bas';

  @override
  String get outfitNoShoesYet => 'Pas encore de chaussures';

  @override
  String outfitPhotoSemantics(String label, String name) {
    return '$label : $name, photo. Ouvre le produit';
  }

  @override
  String get outfitBaseLayers => 'sous-vêtements de base';

  @override
  String get modelLabel => 'Modèle';

  @override
  String get modelSkinTone => 'Teint';

  @override
  String modelSkinToneOption(String tone) {
    return 'Teint $tone';
  }

  @override
  String get modelHaircut => 'Coupe';

  @override
  String get modelHairColour => 'Couleur des cheveux';

  @override
  String modelHairOption(String colour) {
    return 'Cheveux $colour';
  }

  @override
  String get modelHijabColour => 'Couleur du hijab';

  @override
  String modelHijabOption(String colour) {
    return 'Hijab $colour';
  }

  @override
  String get modelHijab => 'Hijab';

  @override
  String get modelSunglasses => 'Lunettes de soleil';

  @override
  String get modelJewellery => 'Bijoux';

  @override
  String modelDescribeHair(
    String figure,
    String tone,
    String colour,
    String cut,
    String outfit,
  ) {
    return 'Modèle $figure au teint $tone, cheveux $colour $cut, portant $outfit';
  }

  @override
  String modelDescribeHijab(
    String figure,
    String tone,
    String colour,
    String outfit,
  ) {
    return 'Modèle $figure au teint $tone avec un hijab $colour, portant $outfit';
  }

  @override
  String modelWithSunglasses(String description) {
    return '$description, lunettes de soleil';
  }

  @override
  String modelWithJewellery(String description) {
    return '$description, bijoux';
  }

  @override
  String get outfitAddJacket => 'Ajouter une veste';

  @override
  String get outfitAddAccessory => 'Ajouter un sac ou une montre';

  @override
  String get outfitPhotoJacket => 'Veste';

  @override
  String get outfitPhotoAccessory => 'Accessoire';

  @override
  String get outfitNoJacketYet => 'Pas encore de veste';

  @override
  String get outfitNoAccessoryYet => 'Pas encore d’accessoire';

  @override
  String get outfitPreviewComingSoon => 'Aperçu bientôt disponible';

  @override
  String get modelBody => 'Silhouette';

  @override
  String get modelHeight => 'Taille';

  @override
  String get modelWeight => 'Poids';

  @override
  String modelHeightValue(int cm) {
    return '$cm cm';
  }

  @override
  String modelWeightValue(int kg) {
    return '$kg kg';
  }

  @override
  String get modelBodyReset => 'Réinitialiser';

  @override
  String get outfitNoPieces =>
      'Aucune pièce pour l’instant. Elles apparaîtront dès que des produits seront ajoutés à la boutique.';

  @override
  String get commonBack => 'Retour';

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get commonView => 'Voir';

  @override
  String get commonCompare => 'Comparer';

  @override
  String get commonTryOn => 'Essayer';

  @override
  String get commonTryAgain => 'Réessayer';

  @override
  String get deferredLoadErrorTitle => 'Cette page ne s’est pas chargée';

  @override
  String get deferredLoadErrorMessage =>
      'Vérifiez votre connexion et réessayez.';

  @override
  String get commonClose => 'Fermer';

  @override
  String get commonOr => 'ou';

  @override
  String get commonSearch => 'Rechercher';

  @override
  String get commonSearchStoresHint =>
      'Rechercher sur Amazon.com.tr, Trendyol et Shein';

  @override
  String get commonClearSearch => 'Effacer la recherche';

  @override
  String get commonShowPassword => 'Afficher le mot de passe';

  @override
  String get commonHidePassword => 'Masquer le mot de passe';

  @override
  String get commonPriceDropped => 'Prix en baisse';

  @override
  String get commonSale => 'Promo';

  @override
  String commonBuyOn(String store) {
    return 'Acheter sur $store';
  }

  @override
  String commonBuyOnFor(String store, String price) {
    return 'Acheter sur $store pour $price';
  }

  @override
  String commonRemoveItem(String name) {
    return 'Retirer $name';
  }

  @override
  String commonButtonLoading(String label) {
    return '$label, chargement';
  }

  @override
  String commonButtonDone(String label) {
    return '$label, terminé';
  }

  @override
  String commonFromStore(String store) {
    return 'Chez $store';
  }

  @override
  String commonPriceLabel(String price) {
    return 'Prix $price';
  }

  @override
  String commonPriceOnSaleLabel(String price, String was, int pct) {
    return 'Prix $price, au lieu de $was, $pct pour cent de réduction';
  }

  @override
  String commonPercentOff(int pct) {
    return '-$pct %';
  }

  @override
  String commonRatedOutOf5(String rating) {
    return 'Noté $rating sur 5';
  }

  @override
  String commonRatedOutOf5WithReviews(String rating, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count avis',
      one: '$count avis',
    );
    return 'Noté $rating sur 5 d’après $_temp0';
  }

  @override
  String commonThousands(String value) {
    return '$value k';
  }

  @override
  String commonEndsIn(int hours, int minutes) {
    return 'Se termine dans $hours heures $minutes minutes';
  }

  @override
  String commonBestSellerNumber(int rank) {
    return 'Meilleure vente numéro $rank';
  }

  @override
  String commonStoreCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count boutiques',
      one: '$count boutique',
    );
    return '$_temp0';
  }

  @override
  String commonProductCardLabel(String name, String price, String store) {
    return '$name, $price sur $store';
  }

  @override
  String commonProductCardLabelDropped(
    String name,
    String price,
    String store,
  ) {
    return '$name, $price sur $store, prix en baisse';
  }

  @override
  String commonProfilePicture(String name) {
    return '$name, photo de profil';
  }

  @override
  String get productCopyLink => 'Copier le lien';

  @override
  String get productLinkCopied => 'Lien copié.';

  @override
  String get productRemoveFromSaved => 'Retirer des favoris';

  @override
  String get productSavedToast =>
      'Enregistré. Retrouvez-le à tout moment dans vos favoris.';

  @override
  String get productRemovedToast => 'Retiré des favoris.';

  @override
  String productBreadcrumb(String category, String subcategory, String title) {
    return 'Accueil  /  $category  /  $subcategory  /  $title';
  }

  @override
  String get productNotFoundTitle => 'Nous n’avons pas trouvé ce produit';

  @override
  String get productNotFoundMessage =>
      'Il est peut-être épuisé partout ou le lien n’est plus valide. Essayez plutôt de le rechercher.';

  @override
  String get productBackToHome => 'Retour à l’accueil';

  @override
  String get productViewFront => 'Vue de face';

  @override
  String get productViewCloseUp => 'Gros plan';

  @override
  String get productViewAngled => 'Vue de biais';

  @override
  String productArtLabel(String title, String view) {
    return '$title, $view';
  }

  @override
  String get productShowReviews => 'Voir les avis';

  @override
  String get productCheapestAt => 'Moins cher chez';

  @override
  String get productSoldBy => 'Vendu par';

  @override
  String productOutOfStores(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count boutiques',
      one: '$count boutique',
    );
    return 'parmi $_temp0';
  }

  @override
  String productPriceDownFrom(String amount, String previous) {
    return '$amount de moins qu’avant ($previous)';
  }

  @override
  String get productDealEndsIn => 'L’offre se termine dans';

  @override
  String get productColourLabel => 'Couleur : ';

  @override
  String get productSize => 'Taille';

  @override
  String productSizeOption(String size) {
    return 'Taille $size';
  }

  @override
  String get productConfirmSize =>
      'Vous confirmerez votre taille sur le site de la boutique.';

  @override
  String get productTryOnModel => 'Essayer sur le modèle';

  @override
  String get productDeliveryNote =>
      'Vous payez et êtes livré directement par la boutique. OnePress vous trouve simplement le meilleur prix.';

  @override
  String get productComparePrices => 'Comparer les prix';

  @override
  String productSamePiecePrices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count prix',
      one: '$count prix',
    );
    return 'Même article, $_temp0.';
  }

  @override
  String get productWhereToBuy => 'Où l’acheter.';

  @override
  String productSavingNote(String store, String amount, String other) {
    return 'En achetant chez $store, vous économisez $amount par rapport à $other.';
  }

  @override
  String get productPricesNote => 'Prix en livres turques.';

  @override
  String get productCheapest => 'Le moins cher';

  @override
  String get productVisitStore => 'Voir la boutique';

  @override
  String get productNotSoldHere => 'Non vendu ici';

  @override
  String get productTabDetails => 'Détails';

  @override
  String get productTabReviews => 'Avis';

  @override
  String get productTabSpecs => 'Caractéristiques';

  @override
  String get productSpecBrand => 'Marque';

  @override
  String get productSpecCategory => 'Catégorie';

  @override
  String get productSpecSoldAt => 'Vendu chez';

  @override
  String productReviewsAcrossStores(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count avis sur l’ensemble des boutiques',
      one: '$count avis sur l’ensemble des boutiques',
    );
    return '$_temp0';
  }

  @override
  String get productReviewsNote =>
      'Les avis sont rédigés par les acheteurs sur le site de chaque boutique. Lisez-les là-bas avant d’acheter.';

  @override
  String productReviewsOn(String store) {
    return 'Avis sur $store';
  }

  @override
  String get productStyleIt => 'L’associer';

  @override
  String get productMoreLikeThis => 'Articles similaires';

  @override
  String get productCompleteTheLook => 'Compléter le look';

  @override
  String get productYouMightLike => 'Vous aimerez aussi';

  @override
  String productAtStore(String store) {
    return 'chez $store';
  }

  @override
  String get productBuy => 'Acheter';

  @override
  String get compareLoadErrorTitle => 'Impossible de charger ces produits';

  @override
  String get compareLoadErrorMessage =>
      'Vérifiez votre connexion et réessayez.';

  @override
  String get comparePickTitle => 'Choisissez 2 ou 3 produits à comparer';

  @override
  String get comparePickMessage =>
      'Dans les résultats de recherche, appuyez sur le bouton de comparaison de chaque produit, puis sur Comparer.';

  @override
  String get compareGoToSearch => 'Aller à la recherche';

  @override
  String get compareSideBySide => 'Côte à côte';

  @override
  String get compareIntro =>
      'Le prix de chaque boutique en livres turques. La meilleure valeur de chaque ligne est mise en évidence.';

  @override
  String get compareDifferentTypesNote =>
      'Ces articles sont de types différents, leurs prix ne sont donc pas directement comparables.';

  @override
  String get compareRowBestPrice => 'Meilleur prix';

  @override
  String get compareLowestPrice => 'Prix le plus bas';

  @override
  String get compareRowRating => 'Note';

  @override
  String compareRatingReviews(String rating, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$rating · $count avis',
      one: '$rating · $count avis',
    );
    return '$_temp0';
  }

  @override
  String get compareRowCategory => 'Catégorie';

  @override
  String get compareRowColours => 'Couleurs';

  @override
  String get compareRowSizes => 'Tailles';

  @override
  String compareBuyTitleOnFor(String title, String store, String price) {
    return 'Acheter $title sur $store pour $price';
  }

  @override
  String compareTryTitleOnModel(String title) {
    return 'Essayer $title sur le modèle';
  }

  @override
  String get compareAddProductHint => 'Ajoutez un produit à comparer';

  @override
  String get compareAddProduct => 'Ajouter un produit';

  @override
  String compareLimitToast(int max) {
    return 'Vous pouvez comparer jusqu’à $max produits. Décochez-en un d’abord.';
  }

  @override
  String compareProductLabel(String name) {
    return 'Comparer $name';
  }

  @override
  String get compareRemoveFrom => 'Retirer de la comparaison';

  @override
  String get compareAddTo => 'Ajouter à la comparaison';

  @override
  String compareRemoveNamed(String name) {
    return 'Retirer $name de la comparaison';
  }

  @override
  String compareSelectedCount(int count, int max) {
    return '$count sur $max sélectionnés';
  }

  @override
  String get compareReady => 'Prêt à comparer';

  @override
  String comparePickMore(int count) {
    return 'Choisissez-en encore $count à comparer';
  }

  @override
  String get compareClear => 'Vider la comparaison';

  @override
  String get compareTray => 'Panneau de comparaison';

  @override
  String get productLoadErrorTitle => 'Ce produit ne s’est pas chargé';

  @override
  String productPriceUpdated(String time) {
    return 'Mis à jour $time';
  }

  @override
  String get productOutOfStock => 'En rupture de stock';

  @override
  String get amazonAlsoTitle => 'Voir aussi sur Amazon.com';

  @override
  String amazonAlsoBody(String query) {
    return 'Découvrez ce qu’Amazon.com propose pour « $query ». Les prix et la livraison sont indiqués sur Amazon. Ceci est un lien d’affiliation.';
  }

  @override
  String get amazonAlsoButton => 'Chercher sur Amazon.com';

  @override
  String get aliexpressAlsoTitle => 'Voir aussi sur AliExpress';

  @override
  String aliexpressAlsoBody(String query) {
    return 'Découvrez ce qu’AliExpress propose pour « $query ». Les prix et la livraison sont indiqués sur AliExpress. Ceci est un lien d’affiliation.';
  }

  @override
  String get aliexpressAlsoButton => 'Chercher sur AliExpress';

  @override
  String get reelRedSea => 'Mer Rouge';

  @override
  String get reelGulfOfAden => 'Golfe d’Aden';

  @override
  String get reelIndianOcean => 'Océan Indien';

  @override
  String get reelBabElMandeb => 'Bab-el-Mandeb';

  @override
  String get reelSeaTitle => 'Mer Rouge et golfe d’Aden';

  @override
  String get reelSeaBody =>
      'L’une des routes maritimes les plus fréquentées au monde, entre l’Europe et l’Asie, aux portes de l’Afrique de l’Est.';

  @override
  String get reelKenya =>
      'Mombasa, sur l’océan Indien, est le plus grand port d’Afrique de l’Est.';

  @override
  String get reelDjibouti =>
      'Au bord du détroit de Bab-el-Mandeb, là où la mer Rouge rejoint le golfe d’Aden.';

  @override
  String get reelSomalia =>
      'Le plus long littoral d’Afrique continentale, le long de l’océan Indien.';

  @override
  String get reelSomaliland => 'Le port de Berbera fait face au golfe d’Aden.';

  @override
  String get reelEthiopia =>
      'Sans accès à la mer : l’essentiel de son commerce passe par le port de Djibouti.';

  @override
  String get eagleTurkeyTitle => 'Türkiye';

  @override
  String get eagleTurkeyBody =>
      'Chez nous. Trendyol et les boutiques de Türkiye, à votre porte.';

  @override
  String get eagleEuropeTitle => 'Europe';

  @override
  String get eagleEuropeBody =>
      'Les marques préférées de l’Europe, à un court vol d’ici.';

  @override
  String get eagleAmericaTitle => 'Amérique';

  @override
  String get eagleAmericaBody => 'Amazon et les grands noms américains.';

  @override
  String get eagleAfricaTitle => 'Afrique';

  @override
  String get eagleAfricaBody =>
      'Artisanat, couleurs et nouvelles marques d’un continent en plein essor.';

  @override
  String get eagleChinaTitle => 'Chine';

  @override
  String get eagleChinaBody => 'Shein et les dernières tendances d’Asie.';

  @override
  String get eagleWorldTitle => 'Le monde entier';

  @override
  String get eagleWorldBody =>
      'Une pression suffit pour ramener chez vous les boutiques du monde.';

  @override
  String get catWomen => 'Femme';

  @override
  String get catMen => 'Homme';

  @override
  String get catTech => 'High-tech';

  @override
  String get catHome => 'Maison';

  @override
  String get genderWomen => 'Femme';

  @override
  String get genderMen => 'Homme';

  @override
  String get genderUnisex => 'Unisexe';

  @override
  String get subWomenDresses => 'Robes';

  @override
  String get subWomenJeans => 'Jeans';

  @override
  String get subWomenActivewear => 'Sport';

  @override
  String get subWomenHandbags => 'Sacs à main';

  @override
  String get subWomenShoes => 'Chaussures';

  @override
  String get subWomenCoats => 'Manteaux et vestes';

  @override
  String get subWomenSwimwear => 'Maillots de bain';

  @override
  String get subWomenBeauty => 'Beauté';

  @override
  String get subWomenClothing => 'Vêtements';

  @override
  String get subWomenAccessories => 'Bijoux et accessoires';

  @override
  String get subMenJeans => 'Jeans';

  @override
  String get subMenShirts => 'Chemises et t-shirts';

  @override
  String get subMenOvershirts => 'Surchemises';

  @override
  String get subMenSportswear => 'Vêtements de sport';

  @override
  String get subMenShoes => 'Chaussures';

  @override
  String get subMenWatches => 'Montres';

  @override
  String get subMenAccessories => 'Portefeuilles et accessoires';

  @override
  String get subMenGrooming => 'Soins';

  @override
  String get subMenCoats => 'Manteaux et vestes';

  @override
  String get subMenClothing => 'Vêtements';

  @override
  String get subTechAudio => 'Écouteurs et casques';

  @override
  String get subTechSmartwatches => 'Montres connectées';

  @override
  String get subTechPhoneAccessories => 'Accessoires téléphone';

  @override
  String get subTechChargers => 'Chargeurs et batteries externes';

  @override
  String get subTechSpeakers => 'Enceintes';

  @override
  String get subTechGadgets => 'Projecteurs et gadgets';

  @override
  String get subHomeLamps => 'Lampes';

  @override
  String get subHomeBedding => 'Linge de lit';

  @override
  String get subHomeKitchen => 'Cuisine';

  @override
  String get subHomeStorage => 'Rangement';

  @override
  String get subHomeDecor => 'Déco et bougies';

  @override
  String get subHomeOutdoor => 'Plein air et sport';

  @override
  String get sortRelevance => 'Pertinence';

  @override
  String get sortPriceLow => 'Prix : croissant';

  @override
  String get sortPriceHigh => 'Prix : décroissant';

  @override
  String get sortRating => 'Mieux notés';

  @override
  String get slotBottom => 'Bas';

  @override
  String get slotTop => 'Hauts et robes';

  @override
  String get slotShoes => 'Chaussures';

  @override
  String get garmentShirt => 'Chemise';

  @override
  String get garmentTee => 'T-shirt';

  @override
  String get garmentKnit => 'Pull';

  @override
  String get garmentDress => 'Robe';

  @override
  String get garmentRobe => 'Abaya / robe longue';

  @override
  String get garmentTrousers => 'Pantalon';

  @override
  String get garmentSkirt => 'Jupe';

  @override
  String get garmentShorts => 'Short';

  @override
  String get garmentSneakers => 'Baskets';

  @override
  String get garmentBoots => 'Bottes';

  @override
  String get skinLight => 'Claire';

  @override
  String get skinLightMedium => 'Claire à moyenne';

  @override
  String get skinMedium => 'Moyenne';

  @override
  String get skinMediumDeep => 'Moyenne à foncée';

  @override
  String get skinDeep => 'Foncée';

  @override
  String get figureWoman => 'Femme';

  @override
  String get figureMan => 'Homme';

  @override
  String get hairBlack => 'Noir';

  @override
  String get hairBrunette => 'Brun';

  @override
  String get hairBlonde => 'Blond';

  @override
  String get hairAuburn => 'Auburn';

  @override
  String get hairPlatinum => 'Platine';

  @override
  String get hairstyleLong => 'Long';

  @override
  String get hairstyleBob => 'Carré';

  @override
  String get hairstyleShort => 'Court';

  @override
  String get hairstyleMedium => 'Mi-long';

  @override
  String get hairstylePonytail => 'Queue de cheval';

  @override
  String get hairstyleBraid => 'Tresse';

  @override
  String get hairstyleSwept => 'Coiffé sur le côté';

  @override
  String get hairstyleAfro => 'Afro';

  @override
  String get colourEcru => 'Écru';

  @override
  String get colourWhite => 'Blanc';

  @override
  String get colourBlack => 'Noir';

  @override
  String get colourCamel => 'Camel';

  @override
  String get colourDenim => 'Denim';

  @override
  String get colourStone => 'Pierre';

  @override
  String get colourOlive => 'Olive';

  @override
  String get colourNavy => 'Bleu marine';

  @override
  String get colourSand => 'Sable';

  @override
  String get colourSage => 'Vert sauge';

  @override
  String get colourRust => 'Rouille';

  @override
  String get colourBlush => 'Rose poudré';

  @override
  String get colourCocoa => 'Cacao';

  @override
  String get colourSilver => 'Argent';

  @override
  String get colourGold => 'Or';

  @override
  String get colourAmber => 'Ambre';

  @override
  String get colourCharcoal => 'Anthracite';

  @override
  String get colourTerracotta => 'Terracotta';

  @override
  String get colourEmerald => 'Émeraude';

  @override
  String get colourBurgundy => 'Bordeaux';

  @override
  String get colourLilac => 'Lilas';

  @override
  String get colourIvory => 'Ivoire';

  @override
  String get styleMinimal => 'Minimaliste';

  @override
  String get styleClassic => 'Classique';

  @override
  String get styleSmartCasual => 'Chic décontracté';

  @override
  String get styleStreetwear => 'Streetwear';

  @override
  String get styleModest => 'Pudique';

  @override
  String get styleAthleisure => 'Sportswear chic';

  @override
  String get styleBoho => 'Bohème';

  @override
  String get slotJacket => 'Vestes';

  @override
  String get slotAccessory => 'Accessoires';

  @override
  String get commonLoading => 'Chargement';

  @override
  String get siteMaintenanceTitle => 'Nous revenons tout de suite';

  @override
  String get siteMaintenanceBody =>
      'OnePress est en cours de mise à jour. Veuillez réessayer dans un petit moment.';

  @override
  String get siteCookieText =>
      'OnePress utilise le stockage de votre navigateur pour mémoriser vos réglages et compter les visites sans données personnelles.';

  @override
  String get siteCookieOk => 'OK';

  @override
  String get siteCookieMore => 'Confidentialité';

  @override
  String get siteNewsletterTitle => 'Les bons plans dans votre boîte mail';

  @override
  String get siteNewsletterBody =>
      'Baisses de prix et nouveaux coupons, environ une fois par semaine. Désabonnement à tout moment.';

  @override
  String get siteNewsletterButton => 'S’abonner';

  @override
  String get siteNewsletterConsent =>
      'J’accepte de recevoir des e-mails de OnePress et j’ai lu la politique de confidentialité.';

  @override
  String get siteNewsletterThanks => 'Merci ! Vous êtes abonné.';

  @override
  String get siteNewsletterNeedConsent =>
      'Veuillez d’abord cocher la case pour donner votre accord.';

  @override
  String get siteContactTitle => 'Envoyez-nous un message';

  @override
  String get siteContactName => 'Votre nom';

  @override
  String get siteContactSubject => 'Objet';

  @override
  String get siteContactMessage => 'Message';

  @override
  String get siteContactSend => 'Envoyer';

  @override
  String get siteContactSent => 'Merci ! Nous vous répondrons par e-mail.';

  @override
  String get siteContactNeedMessage => 'Veuillez écrire un message.';

  @override
  String get siteSendFailed => 'Cela n’a pas fonctionné. Veuillez réessayer.';

  @override
  String get siteCouponsTitle => 'Coupons et bons plans';

  @override
  String get siteCouponsSubtitle =>
      'Codes et offres des boutiques, vérifiés par nos soins.';

  @override
  String get siteCouponCopy => 'Copier le code';

  @override
  String get siteCouponCopied => 'Code copié';

  @override
  String siteCouponEnds(String date) {
    return 'Se termine le $date';
  }

  @override
  String get siteCouponOpen => 'Aller à la boutique';

  @override
  String get siteFeaturedTitle => 'Notre sélection';

  @override
  String get siteFeaturedSubtitle => 'Choisie par l’équipe OnePress.';

  @override
  String get siteCampaignEndedTitle => 'Cette campagne est terminée';

  @override
  String get siteCampaignEndedBody =>
      'Découvrez plutôt les produits tendance du jour.';

  @override
  String get siteFaq => 'FAQ';

  @override
  String get countryPickerTitle => 'Où habitez-vous ?';

  @override
  String get countryPickerBody =>
      'Nous afficherons les vêtements livrés dans votre pays.';

  @override
  String get countryButtonTooltip => 'Pays de livraison';

  @override
  String get countryKenya => 'Kenya';

  @override
  String get countryDjibouti => 'Djibouti';

  @override
  String get countrySomalia => 'Somalie';

  @override
  String get countrySomaliland => 'Somaliland';

  @override
  String get countryEthiopia => 'Éthiopie';
}
