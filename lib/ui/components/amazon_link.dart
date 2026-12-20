import 'package:flutter/material.dart';

import '../../app/links.dart';
import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../l10n/l10n.dart';
import 'buttons.dart';
import 'op_icons.dart';

/// Sends the shopper to Amazon.com's results for [query], through
/// OnePress's affiliate link. For the East Africa shop, which has no Amazon
/// products of its own.
///
/// It shows no price: Amazon lets a site show its prices only through
/// Amazon's own links or its API.
class AmazonSearchCard extends StatelessWidget {
  const AmazonSearchCard({super.key, required this.query});

  /// What to search Amazon.com for.
  final String query;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return _SearchElsewhereCard(
      title: l.amazonAlsoTitle,
      body: l.amazonAlsoBody(query),
      button: l.amazonAlsoButton,
      onPressed: () => openAmazonUsSearch(context, query),
    );
  }
}

/// Sends the shopper to AliExpress's results for [query], through
/// OnePress's affiliate link. It shows no price: those come only from the
/// AliExpress API.
class AliExpressSearchCard extends StatelessWidget {
  const AliExpressSearchCard({super.key, required this.query});

  /// What to search AliExpress for.
  final String query;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return _SearchElsewhereCard(
      title: l.aliexpressAlsoTitle,
      body: l.aliexpressAlsoBody(query),
      button: l.aliexpressAlsoButton,
      onPressed: () => openAliexpressSearch(context, query),
    );
  }
}

/// The card both stores share: a store icon, two lines of words and a
/// button that opens the other store. Stacked on a phone.
class _SearchElsewhereCard extends StatelessWidget {
  const _SearchElsewhereCard({
    required this.title,
    required this.body,
    required this.button,
    required this.onPressed,
  });

  final String title;
  final String body;
  final String button;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final t = context.text;
    final narrow = context.isMobile;

    final words = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: op.background,
            shape: BoxShape.circle,
          ),
          child: Icon(OPIcons.store, size: 20, color: op.muted),
        ),
        const SizedBox(width: OPSpace.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: t.titleSmall),
              const SizedBox(height: 4),
              Text(body, style: t.bodySmall),
            ],
          ),
        ),
      ],
    );
    final action = OPButton(
      label: button,
      variant: OPButtonVariant.secondary,
      trailingIcon: OPIcons.external,
      compact: true,
      expand: narrow,
      onPressed: onPressed,
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: op.card,
        borderRadius: OPRadius.cardAll,
        border: Border.all(color: op.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(OPSpace.lg),
        child: narrow
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  words,
                  const SizedBox(height: OPSpace.lg),
                  action,
                ],
              )
            : Row(
                children: [
                  Expanded(child: words),
                  const SizedBox(width: OPSpace.lg),
                  action,
                ],
              ),
      ),
    );
  }
}
