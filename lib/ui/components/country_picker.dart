import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/market.dart';
import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../data/preferences.dart';
import '../../l10n/l10n.dart';
import 'buttons.dart';
import 'feedback.dart';
import 'op_icons.dart';

/// Whether this build asks shoppers where they live (East Africa shop).
const bool askShopCountry = currentMarket == Market.eastAfrica;

extension ShopCountryLabel on ShopCountry {
  /// The country's name in the shopper's language.
  String label(AppLocalizations l) => switch (this) {
    ShopCountry.kenya => l.countryKenya,
    ShopCountry.djibouti => l.countryDjibouti,
    ShopCountry.somalia => l.countrySomalia,
    ShopCountry.somaliland => l.countrySomaliland,
    ShopCountry.ethiopia => l.countryEthiopia,
  };
}

/// The list of countries; picking one saves it and closes the sheet.
Future<void> showCountryPicker(BuildContext context) {
  return showResponsiveSheet<void>(
    context,
    title: context.l10n.countryPickerTitle,
    builder: (c) => const _CountryList(),
  );
}

/// The header button: the shopper's country code ("KE"), or a pin until
/// they pick. Shown only in the East Africa shop.
class CountryButton extends ConsumerWidget {
  const CountryButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!askShopCountry) return const SizedBox.shrink();
    final country = ref.watch(preferencesProvider.select((p) => p.country));
    final l = context.l10n;
    final tooltip = country == null
        ? l.countryButtonTooltip
        : '${l.countryButtonTooltip}: ${country.label(l)}';
    if (country == null) {
      return OPIconButton(
        icon: Icons.location_on_outlined,
        tooltip: tooltip,
        onPressed: () => showCountryPicker(context),
      );
    }
    return Tooltip(
      message: tooltip,
      child: TextButton.icon(
        onPressed: () => showCountryPicker(context),
        icon: const Icon(Icons.location_on_outlined, size: 18),
        label: Text(country.shipTo),
        style: TextButton.styleFrom(foregroundColor: context.op.ink),
      ),
    );
  }
}

/// The first-visit question, shown over the page until the shopper picks.
class CountryPrompt extends ConsumerWidget {
  const CountryPrompt({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Material(
      color: context.op.card,
      elevation: 6,
      borderRadius: OPRadius.cardAll,
      child: Padding(
        padding: const EdgeInsets.all(OPSpace.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.countryPickerTitle, style: context.text.titleMedium),
            const SizedBox(height: OPSpace.xs),
            Text(l.countryPickerBody, style: context.text.bodyMedium),
            const SizedBox(height: OPSpace.md),
            Wrap(
              spacing: OPSpace.sm,
              runSpacing: OPSpace.sm,
              children: [
                for (final c in ShopCountry.values)
                  OPButton(
                    label: c.label(l),
                    compact: true,
                    variant: OPButtonVariant.secondary,
                    onPressed: () =>
                        ref.read(preferencesProvider.notifier).setCountry(c),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CountryList extends ConsumerWidget {
  const _CountryList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(preferencesProvider).country;
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final c in ShopCountry.values)
          ListTile(
            contentPadding: EdgeInsets.zero,
            selected: c == current,
            selectedColor: context.op.ink,
            leading: const Icon(Icons.location_on_outlined),
            title: Text(c.label(l)),
            trailing: c == current
                ? Icon(OPIcons.check, color: context.op.primary)
                : null,
            onTap: () {
              ref.read(preferencesProvider.notifier).setCountry(c);
              Navigator.of(context).pop();
            },
          ),
      ],
    );
  }
}
