import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../l10n/l10n.dart';
import 'buttons.dart';
import 'op_icons.dart';

/// Centres content at a maximum of 1280px with responsive side gutters.
class PageContainer extends StatelessWidget {
  const PageContainer({
    super.key,
    required this.child,
    this.maxWidth = OPBreakpoints.maxContent,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final double maxWidth;

  /// Extra padding inside the gutters (usually vertical).
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth + context.gutter * 2),
        // Always take the full page width so content is left-aligned
        // instead of shrinking and centring.
        child: SizedBox(
          width: double.infinity,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: context.gutter)
                .add(padding),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// [text] in capitals, following the current language's rules (Turkish
/// dotted i becomes İ, dotless ı becomes I).
String upperCaseFor(BuildContext context, String text) {
  if (Localizations.localeOf(context).languageCode == 'tr') {
    text = text.replaceAll('i', 'İ').replaceAll('ı', 'I');
  }
  return text.toUpperCase();
}

/// 12px uppercase label with letter spacing.
class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Text(
      upperCaseFor(context, text),
      style: context.text.labelSmall!.copyWith(color: color),
    );
  }
}

/// Section title in Fraunces with an optional subtitle and "See all" action.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.eyebrow,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.trailing,
  });

  final String title;
  final String? eyebrow;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Replaces the action button, e.g. a countdown.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (eyebrow != null) ...[
                Eyebrow(eyebrow!),
                const SizedBox(height: OPSpace.sm),
              ],
              Semantics(
                header: true,
                child: Text(title, style: context.sectionTitleStyle),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 6),
                Text(
                  subtitle!,
                  style: context.text.bodyMedium!.copyWith(color: op.muted),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: OPSpace.lg),
          trailing!,
        ] else if (actionLabel != null) ...[
          const SizedBox(width: OPSpace.sm),
          OPButton(
            label: actionLabel!,
            onPressed: onAction,
            variant: OPButtonVariant.ghost,
            trailingIcon: OPIcons.forward,
            compact: true,
          ),
        ],
      ],
    );
  }
}

/// Hairline with a word in the middle: ——— or ———
class OrDivider extends StatelessWidget {
  const OrDivider({super.key, this.label});

  /// Defaults to "or".
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: OPSpace.lg),
          child: Text(
            label ?? context.l10n.commonOr,
            style: context.text.bodySmall,
          ),
        ),
        const Expanded(child: Divider()),
      ],
    );
  }
}

/// Friendly empty state with an icon, message and optional action.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(color: op.tint, shape: BoxShape.circle),
              child: Icon(icon, size: 30, color: op.primary),
            ),
            const SizedBox(height: OPSpace.xl),
            Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: context.text.headlineSmall,
              ),
            ),
            const SizedBox(height: OPSpace.sm),
            Text(
              message,
              textAlign: TextAlign.center,
              style: context.text.bodyMedium!.copyWith(color: op.muted),
            ),
            if (actionLabel != null) ...[
              const SizedBox(height: OPSpace.xl),
              OPButton(label: actionLabel!, onPressed: onAction),
            ],
          ],
        ),
      ),
    );
  }
}
