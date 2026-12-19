import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../data/models/product.dart';
import '../../data/models/store.dart';
import '../../l10n/l10n.dart';
import '../../l10n/labels.dart';
import 'buttons.dart';
import 'inputs.dart';
import 'country_picker.dart';
import 'language_picker.dart';
import 'layout.dart';
import 'logo.dart';
import 'op_icons.dart';

/// Desktop and tablet header: logo, search, Saved, Outfit Builder, language,
/// account.
class SiteHeader extends StatelessWidget {
  const SiteHeader({super.key});

  static const double height = 88;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    // Read from the router, not GoRouterState.of, so the header also works
    // on the 404 page, which has no route state.
    final path = GoRouter.of(context)
        .routerDelegate
        .currentConfiguration
        .uri
        .path;
    final wide = context.isDesktop;
    final l = context.l10n;

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: op.background,
        border: Border(bottom: BorderSide(color: op.border)),
      ),
      child: PageContainer(
        child: Row(
          children: [
            Semantics(
              link: true,
              label: l.navHomeLink,
              excludeSemantics: true,
              child: InkWell(
                onTap: () => context.go(Routes.home),
                borderRadius: OPRadius.inputAll,
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                  child: OPLogo(size: 36),
                ),
              ),
            ),
            SizedBox(width: wide ? OPSpace.xxl : OPSpace.lg),
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: OPSearchField(
                    onSubmitted: (q) => context.go(Routes.searchFor(q)),
                  ),
                ),
              ),
            ),
            const SizedBox(width: OPSpace.lg),
            if (wide) ...[
              _HeaderLink(
                icon: OPIcons.saved,
                label: l.navSaved,
                selected: path == Routes.saved,
                onTap: () => context.go(Routes.saved),
              ),
              _HeaderLink(
                icon: OPIcons.outfit,
                label: l.navOutfitBuilder,
                selected: path == Routes.outfit,
                onTap: () => context.go(Routes.outfit),
              ),
            ] else ...[
              OPIconButton(
                icon: OPIcons.saved,
                tooltip: l.navSaved,
                selected: path == Routes.saved,
                onPressed: () => context.go(Routes.saved),
              ),
              OPIconButton(
                icon: OPIcons.outfit,
                tooltip: l.navOutfitBuilder,
                selected: path == Routes.outfit,
                onPressed: () => context.go(Routes.outfit),
              ),
            ],
            const CountryButton(),
            const LanguageButton(),
            const SizedBox(width: OPSpace.xs),
            OPIconButton(
              icon: OPIcons.account,
              tooltip: l.navAccount,
              filled: true,
              selected: path == Routes.account,
              onPressed: () => context.go(Routes.account),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderLink extends StatelessWidget {
  const _HeaderLink({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final colour = selected ? op.primary : op.ink;
    return Semantics(
      selected: selected,
      child: TextButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 20),
        label: Text(label),
        style: ButtonStyle(
          foregroundColor: WidgetStatePropertyAll(colour),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.hovered)
                ? op.tint
                : Colors.transparent,
          ),
          textStyle: WidgetStatePropertyAll(
            context.text.labelLarge!.copyWith(fontSize: OPFontSize.compact),
          ),
        ),
      ),
    );
  }
}

/// Keeps [SiteHeader] pinned at the top of a [CustomScrollView].
class SiteHeaderDelegate extends SliverPersistentHeaderDelegate {
  const SiteHeaderDelegate();

  @override
  double get minExtent => SiteHeader.height;

  @override
  double get maxExtent => SiteHeader.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => const SiteHeader();

  @override
  bool shouldRebuild(covariant SiteHeaderDelegate oldDelegate) => false;
}

/// Charcoal footer with links and the affiliate commission note.
class SiteFooter extends StatelessWidget {
  const SiteFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final mobile = context.isMobile;
    final muted = context.text.bodySmall!.copyWith(color: op.onCharcoalMuted);
    final l = context.l10n;

    final brand = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const OPLogo(size: 26, onDark: true),
          const SizedBox(height: OPSpace.md),
          Text(
            l.navFooterTagline,
            style: muted.copyWith(fontSize: OPFontSize.compact, height: 1.55),
          ),
        ],
      ),
    );

    final columns = [
      _FooterColumn(
        title: l.navFooterShop,
        links: [
          for (final c in ProductCategory.values)
            (c.labelOf(context), () => context.go(Routes.searchCategory(c))),
        ],
      ),
      _FooterColumn(
        title: l.navFooterTools,
        links: [
          (l.navOutfitBuilder, () => context.go(Routes.outfit)),
          (l.navSaved, () => context.go(Routes.saved)),
          (l.navCompare, () => context.go(Routes.compare)),
          (l.navAccount, () => context.go(Routes.account)),
        ],
      ),
      _FooterColumn(
        title: l.navFooterStores,
        links: [
          for (final s in Store.shown)
            (s.label, () => context.go(Routes.searchFor(s.label))),
        ],
      ),
      _FooterColumn(
        title: l.navFooterCompany,
        links: [
          (l.navAbout, () => context.go(Routes.about)),
          (l.navContact, () => context.go(Routes.contact)),
          (l.siteFaq, () => context.go(Routes.faq)),
          (
            l.navAffiliateDisclosure,
            () => context.go(Routes.affiliateDisclosure),
          ),
        ],
      ),
    ];

    return ColoredBox(
      color: op.charcoal,
      child: PageContainer(
        padding: EdgeInsets.symmetric(
          vertical: mobile ? OPSpace.xxl : OPSpace.huge,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Under desktop width the four link columns need the full row.
            if (!context.isDesktop) ...[
              brand,
              const SizedBox(height: OPSpace.xl),
              Wrap(
                spacing: OPSpace.xxl,
                runSpacing: OPSpace.xl,
                children: columns,
              ),
            ] else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.topStart,
                      child: brand,
                    ),
                  ),
                  for (final c in columns) ...[
                    const SizedBox(width: OPSpace.xxl),
                    c,
                  ],
                ],
              ),
            const SizedBox(height: OPSpace.xxl),
            Divider(color: op.onCharcoal.withValues(alpha: 0.12)),
            const SizedBox(height: OPSpace.lg),
            Text(
              l.navFooterCommission(l.infoAffiliateAmazonBody),
              style: muted,
            ),
            const SizedBox(height: OPSpace.sm),
            Wrap(
              spacing: OPSpace.xl,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('© 2026 OnePress', style: muted),
                _FooterLink(
                  l.navPrivacyPolicy,
                  () => context.go(Routes.privacy),
                ),
                _FooterLink(l.navTermsOfUse, () => context.go(Routes.terms)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FooterColumn extends StatelessWidget {
  const _FooterColumn({required this.title, required this.links});

  final String title;
  final List<(String, VoidCallback)> links;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Eyebrow(title, color: op.onCharcoalMuted),
        const SizedBox(height: OPSpace.sm),
        for (final (label, onTap) in links) _FooterLink(label, onTap),
      ],
    );
  }
}

class _FooterLink extends StatelessWidget {
  const _FooterLink(this.label, this.onTap);

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    return TextButton(
      onPressed: onTap,
      style: ButtonStyle(
        padding: const WidgetStatePropertyAll(EdgeInsets.zero),
        // At least 48x48 so the touch area is big enough, inside the button
        // itself: Material's padded tap target would centre short links
        // ("Men", "FAQ") in a 48-pixel box, out of line with the others.
        minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        alignment: AlignmentDirectional.centerStart,
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.hovered) ||
                  states.contains(WidgetState.focused)
              ? op.onCharcoal
              : op.onCharcoalMuted,
        ),
        textStyle: WidgetStatePropertyAll(
          context.text.bodyMedium!.copyWith(fontSize: OPFontSize.compact),
        ),
      ),
      child: Text(label),
    );
  }
}
