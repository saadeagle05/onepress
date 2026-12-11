import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/motion.dart';
import '../../app/router.dart';
import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../l10n/l10n.dart';
import 'op_icons.dart';

enum NavTab {
  home('Home', OPIcons.home, Routes.home),
  search('Search', OPIcons.search, Routes.search),
  outfit('Outfit', OPIcons.outfit, Routes.outfit),
  saved('Saved', OPIcons.saved, Routes.saved),
  account('Account', OPIcons.account, Routes.account);

  const NavTab(this.label, this.icon, this.path);
  final String label;
  final IconData icon;
  final String path;

  /// [label] in the shopper's language.
  String labelOf(BuildContext context) {
    final l = context.l10n;
    return switch (this) {
      NavTab.home => l.navHome,
      NavTab.search => l.navSearch,
      NavTab.outfit => l.navOutfit,
      NavTab.saved => l.navSaved,
      NavTab.account => l.navAccount,
    };
  }

  static NavTab? forLocation(String path) {
    for (final tab in values) {
      if (tab.path == path) return tab;
    }
    return null;
  }
}

/// Wraps the five main tabs. Under 600px it adds the bottom navigation;
/// wider screens navigate from the header instead.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!context.isMobile) return child;
    return Scaffold(
      body: child,
      bottomNavigationBar: OPBottomNav(current: NavTab.forLocation(location)),
    );
  }
}

/// Home, Search, a raised coral Outfit button, Saved, Account.
class OPBottomNav extends StatelessWidget {
  const OPBottomNav({super.key, required this.current});

  final NavTab? current;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: op.card,
        border: Border(top: BorderSide(color: op.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: OPSize.bottomNav,
          child: Semantics(
            container: true,
            explicitChildNodes: true,
            label: context.l10n.navMainNavigation,
            child: Row(
              children: [
                _NavItem(tab: NavTab.home, selected: current == NavTab.home),
                _NavItem(
                  tab: NavTab.search,
                  selected: current == NavTab.search,
                ),
                Expanded(
                  child: _OutfitButton(selected: current == NavTab.outfit),
                ),
                _NavItem(tab: NavTab.saved, selected: current == NavTab.saved),
                _NavItem(
                  tab: NavTab.account,
                  selected: current == NavTab.account,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.tab, required this.selected});

  final NavTab tab;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final colour = selected ? op.primary : op.muted;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: tab.labelOf(context),
        excludeSemantics: true,
        child: InkResponse(
          onTap: () => context.go(tab.path),
          radius: 32,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(tab.icon, color: colour, size: 23),
              const SizedBox(height: 3),
              AnimatedDefaultTextStyle(
                duration: OPMotion.medium,
                style: context.text.labelMedium!.copyWith(
                  fontSize: OPFontSize.micro,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: colour,
                ),
                child: Text(tab.labelOf(context), maxLines: 1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OutfitButton extends StatelessWidget {
  const _OutfitButton({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    return Semantics(
      button: true,
      selected: selected,
      label: context.l10n.navOutfitBuilder,
      excludeSemantics: true,
      child: Center(
        child: Transform.translate(
          offset: const Offset(0, -12),
          child: PressScale(
            child: Material(
              color: op.primary,
              shape: CircleBorder(side: BorderSide(color: op.card, width: 4)),
              elevation: 0,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => context.go(Routes.outfit),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: op.primary.withValues(alpha: 0.32),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: SizedBox.square(
                    dimension: 58,
                    child: Icon(OPIcons.outfit, color: op.onPrimary, size: 26),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
