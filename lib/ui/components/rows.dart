import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../l10n/l10n.dart';
import 'layout.dart';
import 'op_icons.dart';

/// Round avatar with the person's initials in Fraunces.
class OPAvatar extends StatelessWidget {
  const OPAvatar({super.key, required this.name, this.size = 56});

  final String name;
  final double size;

  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    return Semantics(
      label: context.l10n.commonProfilePicture(name),
      excludeSemantics: true,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: op.tint,
          shape: BoxShape.circle,
          border: Border.all(color: op.card, width: 3),
          boxShadow: OPShadows.soft,
        ),
        child: Text(
          _initials,
          style: context.text.headlineSmall!.copyWith(
            fontSize: size * 0.38,
            color: op.primary,
            height: 1,
          ),
        ),
      ),
    );
  }
}

/// A settings row: icon, title, optional subtitle and a trailing widget
/// (a chevron by default).
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.trailing,
    this.destructive = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final large = context.isMobile;
    final ink = destructive ? op.primary : op.ink;

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: large ? 64 : 58),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: OPSpace.lg,
              vertical: 10,
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: destructive ? op.tint : op.background,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 20, color: ink),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: context.text.bodyMedium!.copyWith(
                          fontWeight: FontWeight.w500,
                          color: ink,
                        ),
                      ),
                      if (subtitle != null)
                        Text(subtitle!, style: context.text.bodySmall),
                    ],
                  ),
                ),
                const SizedBox(width: OPSpace.sm),
                trailing ??
                    (onTap != null
                        ? Icon(OPIcons.chevronRight, color: op.muted)
                        : const SizedBox.shrink()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A [SettingsRow] with a switch. Tapping anywhere on the row toggles it, and
/// screen readers read the row title as the switch label.
class SwitchRow extends StatelessWidget {
  const SwitchRow({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    // One screen-reader node for the whole row: "Dark mode, switch, on".
    // The visual switch is hidden from semantics so it isn't announced again
    // without a label.
    return Semantics(
      label: title,
      hint: subtitle,
      toggled: value,
      enabled: true,
      onTap: () => onChanged(!value),
      excludeSemantics: true,
      child: SettingsRow(
        icon: icon,
        title: title,
        subtitle: subtitle,
        onTap: () => onChanged(!value),
        trailing: Switch(value: value, onChanged: onChanged),
      ),
    );
  }
}

/// A card that stacks rows with hairline dividers between them.
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({super.key, required this.children, this.title});

  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: 4,
              bottom: OPSpace.sm,
            ),
            child: Text(
              upperCaseFor(context, title!),
              style: context.text.labelSmall,
            ),
          ),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: op.card,
            borderRadius: OPRadius.cardAll,
            border: Border.all(color: op.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const Divider(indent: 70),
                children[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}
