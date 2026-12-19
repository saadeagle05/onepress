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
    final op = context.op;
    final t = context.text;
    final l = context.l10n;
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
              Text(l.amazonAlsoTitle, style: t.titleSmall),
              const SizedBox(height: 4),
              Text(l.amazonAlsoBody(query), style: t.bodySmall),
            ],
          ),
        ),
      ],
    );
    final button = OPButton(
      label: l.amazonAlsoButton,
      variant: OPButtonVariant.secondary,
      trailingIcon: OPIcons.external,
      compact: true,
      expand: narrow,
      onPressed: () => openAmazonUsSearch(context, query),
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
                  button,
                ],
              )
            : Row(
                children: [
                  Expanded(child: words),
                  const SizedBox(width: OPSpace.lg),
                  button,
                ],
              ),
      ),
    );
  }
}
