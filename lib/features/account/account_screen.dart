import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/motion.dart';
import '../../app/router.dart';
import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../data/auth.dart';
import '../../data/models/store.dart';
import '../../data/preferences.dart';
import '../../l10n/l10n.dart';
import '../../l10n/labels.dart';
import '../../ui/components/components.dart';
import 'account_sheets.dart';

/// Account and settings: profile, style, preferences, stores,
/// price-drop alerts, dark mode and log out.
class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final desktop = context.isDesktop;
    final l = context.l10n;

    final content = desktop
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Eyebrow(l.accountEyebrow),
              const SizedBox(height: OPSpace.md),
              Semantics(
                header: true,
                child: Text(
                  l.accountTitleDesktop,
                  style: context.pageTitleStyle,
                ),
              ),
              const SizedBox(height: OPSpace.xxl),
              const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 360,
                    child: FadeSlideIn(child: _ProfileCard()),
                  ),
                  SizedBox(width: OPSpace.xxl),
                  Expanded(child: _SettingsList()),
                ],
              ),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(l.accountTitle, style: context.pageTitleStyle),
              ),
              const SizedBox(height: OPSpace.xl),
              const FadeSlideIn(child: _ProfileCard()),
              const SizedBox(height: OPSpace.xl),
              const _SettingsList(),
            ],
          );

    final scroll = SingleChildScrollView(
      child: Column(
        children: [
          PageContainer(
            maxWidth: desktop ? OPBreakpoints.maxContent : 640,
            padding: EdgeInsets.symmetric(
              vertical: desktop ? OPSpace.xxxl : OPSpace.xl,
            ),
            child: content,
          ),
          if (desktop) ...[
            const SizedBox(height: OPSpace.xxl),
            const SiteFooter(),
          ],
        ],
      ),
    );

    if (context.isMobile) {
      return Scaffold(body: SafeArea(bottom: false, child: scroll));
    }
    return Scaffold(
      body: Column(
        children: [
          const SiteHeader(),
          Expanded(child: scroll),
        ],
      ),
    );
  }
}

/// Avatar, name, email and style chips.
class _ProfileCard extends ConsumerWidget {
  const _ProfileCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final op = context.op;
    final l = context.l10n;
    final user = ref.watch(authProvider);
    final prefs = ref.watch(preferencesProvider);
    final guest = user == null || user.isGuest;
    final name =
        prefs.displayName ?? (guest ? l.accountGuestName : user.displayName(l));
    final email = prefs.email ?? user?.email;
    final desktop = context.isDesktop;

    final identity = [
      OPAvatar(name: name, size: desktop ? 80 : 60),
      SizedBox(
        width: desktop ? 0 : OPSpace.lg,
        height: desktop ? OPSpace.lg : 0,
      ),
    ];
    final nameBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(name, style: context.text.headlineSmall),
        const SizedBox(height: 2),
        Text(
          email ?? l.accountBrowsingAsGuest,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.bodySmall,
        ),
      ],
    );

    return Container(
      padding: const EdgeInsets.all(OPSpace.xl),
      decoration: BoxDecoration(
        color: op.card,
        borderRadius: OPRadius.panelAll,
        border: Border.all(color: op.border),
        boxShadow: OPShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (desktop) ...[
            ...identity,
            nameBlock,
          ] else
            Row(
              children: [
                ...identity,
                Expanded(child: nameBlock),
              ],
            ),
          const SizedBox(height: OPSpace.xl),
          Eyebrow(l.accountYourStyle),
          const SizedBox(height: OPSpace.sm),
          Wrap(
            spacing: OPSpace.sm,
            runSpacing: OPSpace.sm,
            children: [
              for (final style in styleOptions)
                OPChip(
                  // Stored in English; shown in the shopper's language.
                  label: styleName(context, style),
                  dense: true,
                  selected: prefs.styles.contains(style),
                  onTap: () =>
                      ref.read(preferencesProvider.notifier).toggleStyle(style),
                ),
            ],
          ),
          const SizedBox(height: OPSpace.xl),
          if (guest)
            OPButton(
              label: l.accountLogInOrCreate,
              expand: true,
              onPressed: () => context.go(Routes.login),
            )
          else
            OPButton(
              label: l.accountEditProfile,
              variant: OPButtonVariant.secondary,
              icon: OPIcons.details,
              expand: true,
              onPressed: () =>
                  showPersonalDetails(context, name: name, email: email ?? ''),
            ),
        ],
      ),
    );
  }
}

class _SettingsList extends ConsumerWidget {
  const _SettingsList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final user = ref.watch(authProvider);
    final prefs = ref.watch(preferencesProvider);
    final dark = ref.watch(themeModeProvider) == ThemeMode.dark;
    final guest = user == null || user.isGuest;
    final name =
        prefs.displayName ?? user?.displayName(l) ?? l.accountGuestName;
    final email = prefs.email ?? user?.email ?? '';
    final stores = Store.values
        .where(prefs.stores.contains)
        .map((s) => s.label)
        .join(l.outfitListSeparator);

    return StaggeredList(
      spacing: OPSpace.xl,
      initialDelay: const Duration(milliseconds: 80),
      children: [
        SettingsGroup(
          title: l.accountGroupAccount,
          children: [
            SettingsRow(
              icon: OPIcons.details,
              title: l.accountPersonalDetails,
              subtitle: guest ? l.accountLogInToAddDetails : email,
              onTap: guest
                  ? () => context.go(Routes.login)
                  : () =>
                        showPersonalDetails(context, name: name, email: email),
            ),
            SettingsRow(
              icon: OPIcons.preferences,
              title: l.accountPreferences,
              subtitle: l.accountSizesSummary(
                prefs.clothingSize,
                prefs.shoeSize,
              ),
              onTap: () => showSizePreferences(context),
            ),
            SettingsRow(
              icon: OPIcons.store,
              title: l.accountPreferredStores,
              subtitle: stores,
              onTap: () => showPreferredStores(context),
            ),
          ],
        ),
        SettingsGroup(
          title: l.accountGroupNotifications,
          children: [
            SwitchRow(
              icon: OPIcons.alerts,
              title: l.accountPriceDropAlerts,
              subtitle: l.accountPriceDropAlertsSubtitle,
              // A guest gets alerts only after leaving an email to send them
              // to (or logging in).
              value: prefs.priceAlerts && (!guest || prefs.email != null),
              onChanged: (on) async {
                if (on && guest && prefs.email == null) {
                  // The sheet saves the email and turns alerts on itself.
                  await showPriceAlertSignUp(context);
                  return;
                }
                ref.read(preferencesProvider.notifier).setPriceAlerts(on);
                showOPToast(
                  context,
                  on ? l.accountPriceDropAlertsOn : l.accountPriceDropAlertsOff,
                  icon: OPIcons.alerts,
                );
              },
            ),
          ],
        ),
        SettingsGroup(
          title: l.accountGroupAppearance,
          children: [
            SwitchRow(
              icon: dark ? OPIcons.darkMode : OPIcons.lightMode,
              title: l.accountDarkMode,
              subtitle: l.accountDarkModeSubtitle,
              value: dark,
              onChanged: (on) =>
                  ref.read(themeModeProvider.notifier).setDark(on),
            ),
            SettingsRow(
              icon: OPIcons.language,
              title: l.accountLanguage,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    prefs.language.nativeName,
                    style: context.text.bodySmall,
                  ),
                  const SizedBox(width: OPSpace.xs),
                  Icon(OPIcons.chevronRight, color: context.op.muted),
                ],
              ),
              onTap: () => showLanguagePicker(context),
            ),
          ],
        ),
        SettingsGroup(
          title: l.accountGroupSupport,
          children: [
            SettingsRow(
              icon: OPIcons.help,
              title: l.accountHelp,
              subtitle: l.accountHelpSubtitle,
              onTap: () => showHelp(context),
            ),
            SettingsRow(
              icon: OPIcons.mail,
              title: l.accountContactUs,
              subtitle: l.accountContactUsSubtitle,
              onTap: () => context.push(Routes.contact),
            ),
            SettingsRow(
              icon: OPIcons.info,
              title: l.accountAboutOnePress,
              subtitle: l.accountAboutSubtitle,
              onTap: () => context.push(Routes.about),
            ),
          ],
        ),
        SettingsGroup(
          title: l.accountGroupLegal,
          children: [
            SettingsRow(
              icon: OPIcons.lock,
              title: l.accountPrivacyPolicy,
              onTap: () => context.push(Routes.privacy),
            ),
            SettingsRow(
              icon: OPIcons.details,
              title: l.accountTermsOfUse,
              onTap: () => context.push(Routes.terms),
            ),
            SettingsRow(
              icon: OPIcons.tag,
              title: l.accountAffiliateDisclosure,
              onTap: () => context.push(Routes.affiliateDisclosure),
            ),
          ],
        ),
        SettingsGroup(
          children: [
            if (guest)
              SettingsRow(
                icon: OPIcons.account,
                title: l.accountLogIn,
                onTap: () => context.go(Routes.login),
              )
            else
              SettingsRow(
                icon: OPIcons.logout,
                title: l.accountLogOut,
                destructive: true,
                onTap: () {
                  ref.read(authProvider.notifier).logOut();
                  context.go(Routes.login);
                },
              ),
          ],
        ),
      ],
    );
  }
}
