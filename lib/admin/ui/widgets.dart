import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../data/preferences.dart';
import '../../l10n/l10n.dart';
import '../../ui/components/components.dart';

/// The admin pages' building blocks. They use the shop's tokens and
/// components (OPButton, OPCard, EmptyState, toasts), so the panel looks
/// like the shop.

/// A page: title, optional subtitle and actions, then [child].
class AdminPage extends StatelessWidget {
  const AdminPage({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    required this.child,
    this.scroll = true,
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final Widget child;

  /// Wrap [child] in a scroll view. Turn off for pages that scroll a list
  /// themselves.
  final bool scroll;

  @override
  Widget build(BuildContext context) {
    final pad = context.isMobile ? OPSpace.lg : OPSpace.xxl;
    final header = Wrap(
      spacing: OPSpace.md,
      runSpacing: OPSpace.md,
      crossAxisAlignment: WrapCrossAlignment.center,
      alignment: WrapAlignment.spaceBetween,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: context.isMobile
                      ? context.text.headlineSmall
                      : context.text.headlineMedium,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: OPSpace.xs),
                Text(
                  subtitle!,
                  style: context.text.bodyMedium!.copyWith(
                    color: context.op.muted,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (actions.isNotEmpty)
          Wrap(spacing: OPSpace.sm, runSpacing: OPSpace.sm, children: actions),
      ],
    );
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        const SizedBox(height: OPSpace.xl),
        if (scroll) child else Expanded(child: child),
      ],
    );
    return scroll
        ? SingleChildScrollView(padding: EdgeInsets.all(pad), child: body)
        : Padding(padding: EdgeInsets.all(pad), child: body);
  }
}

/// A bordered card with an optional title row.
class AdminCard extends StatelessWidget {
  const AdminCard({
    super.key,
    this.title,
    this.trailing,
    required this.child,
    this.padding = const EdgeInsets.all(OPSpace.xl),
  });

  final String? title;
  final Widget? trailing;
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    return Container(
      decoration: BoxDecoration(
        color: op.card,
        borderRadius: OPRadius.cardAll,
        border: Border.all(color: op.border),
        boxShadow: OPShadows.soft,
      ),
      padding: padding,
      // Rows inside (list tiles, switches) show their ripple on the card.
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (title != null) ...[
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        title!,
                        style: context.text.titleMedium!.copyWith(
                          fontFamily: 'Fraunces',
                          fontSize: 20,
                        ),
                      ),
                    ),
                  ),
                  ?trailing,
                ],
              ),
              const SizedBox(height: OPSpace.lg),
            ],
            child,
          ],
        ),
      ),
    );
  }
}

/// A headline number: label, big value, small note.
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.label,
    required this.value,
    this.note,
    this.icon,
    this.onTap,
  });

  final String label;
  final String value;
  final String? note;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    return OPCard(
      onTap: onTap,
      padding: const EdgeInsets.all(OPSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: OPSize.iconSmall, color: op.primary),
                const SizedBox(width: OPSpace.sm),
              ],
              Expanded(
                child: Text(
                  label,
                  style: context.text.bodySmall!.copyWith(color: op.muted),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: OPSpace.sm),
          Text(
            value,
            style: context.text.headlineSmall!.copyWith(fontFamily: 'Fraunces'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (note != null) ...[
            const SizedBox(height: OPSpace.xs),
            Text(
              note!,
              style: context.text.bodySmall!.copyWith(
                color: op.muted,
                fontSize: OPFontSize.caption,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}

/// Grid of [StatTile]s that fits the width.
class StatGrid extends StatelessWidget {
  const StatGrid({super.key, required this.children, this.minWidth = 200});
  final List<Widget> children;
  final double minWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final cols = (c.maxWidth / minWidth).floor().clamp(1, 6);
        final w = (c.maxWidth - (cols - 1) * OPSpace.md) / cols;
        return Wrap(
          spacing: OPSpace.md,
          runSpacing: OPSpace.md,
          children: [for (final ch in children) SizedBox(width: w, child: ch)],
        );
      },
    );
  }
}

enum Tone { good, warning, bad, neutral, info }

/// Status colours. Always shown with an icon and a word, never colour alone.
Color toneColor(BuildContext context, Tone tone) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  return switch (tone) {
    Tone.good => dark ? const Color(0xFF6FCF97) : const Color(0xFF2E7D4F),
    Tone.warning => dark ? const Color(0xFFE5B85C) : OPColors.star,
    Tone.bad => context.op.primary,
    Tone.info => dark ? const Color(0xFF4A9BE0) : const Color(0xFF1F78B4),
    Tone.neutral => context.op.muted,
  };
}

IconData toneIcon(Tone tone) => switch (tone) {
  Tone.good => Icons.check_circle_outline_rounded,
  Tone.warning => Icons.warning_amber_rounded,
  Tone.bad => Icons.error_outline_rounded,
  Tone.info => Icons.info_outline_rounded,
  Tone.neutral => Icons.radio_button_unchecked_rounded,
};

/// A small rounded label: "Published", "Locked", "In stock".
class StatusPill extends StatelessWidget {
  const StatusPill(this.label, {super.key, this.tone = Tone.neutral});
  final String label;
  final Tone tone;

  @override
  Widget build(BuildContext context) {
    final c = toneColor(context, tone);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: OPRadius.pillAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(toneIcon(tone), size: 13, color: c),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: context.text.labelSmall!.copyWith(
                color: c,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Loading, error and data for an [AsyncValue]. Loading shows a short
/// spinner; errors offer "Try again".
class AsyncBody<T> extends StatelessWidget {
  const AsyncBody({
    super.key,
    required this.value,
    required this.builder,
    this.onRetry,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) builder;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return value.when(
      skipLoadingOnRefresh: true,
      data: builder,
      loading: () => const LoadingBox(),
      error: (e, _) => ErrorBox(error: e, onRetry: onRetry),
    );
  }
}

class LoadingBox extends StatelessWidget {
  const LoadingBox({super.key, this.height = 160});
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: Center(
      child: SizedBox(
        width: 26,
        height: 26,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          color: context.op.primary,
          semanticsLabel: context.l10n.admLoading,
        ),
      ),
    ),
  );
}

class ErrorBox extends StatelessWidget {
  const ErrorBox({super.key, required this.error, this.onRetry});
  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final denied = '$error'.contains('permission-denied');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: OPSpace.xxl),
      child: EmptyState(
        icon: denied ? OPIcons.lock : OPIcons.info,
        title: denied ? l.admErrorDeniedTitle : l.admErrorTitle,
        message: denied ? l.admErrorDeniedMessage : l.admErrorMessage,
        actionLabel: onRetry == null ? null : l.commonTryAgain,
        onAction: onRetry,
      ),
    );
  }
}

/// An empty list: icon, title, message, optional action.
class EmptyBox extends StatelessWidget {
  const EmptyBox({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.inbox_outlined,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: OPSpace.xxxl),
    child: EmptyState(
      icon: icon,
      title: title,
      message: message,
      actionLabel: actionLabel,
      onAction: onAction,
    ),
  );
}

/// Asks before something that can't be undone. Returns true to go ahead.
Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String message,
  String? confirmLabel,
  bool danger = true,
}) async {
  final l = context.l10n;
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Text(message),
      ),
      actions: [
        OPButton(
          label: l.admCancel,
          variant: OPButtonVariant.ghost,
          compact: true,
          onPressed: () => Navigator.pop(context, false),
        ),
        OPButton(
          label: confirmLabel ?? l.admDelete,
          variant: danger ? OPButtonVariant.primary : OPButtonVariant.dark,
          compact: true,
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    ),
  );
  return ok ?? false;
}

/// Runs [action], then shows "Saved" or the error. Returns whether it
/// worked.
Future<bool> runWithToast(
  BuildContext context,
  Future<void> Function() action, {
  String? success,
}) async {
  final l = context.l10n;
  try {
    await action();
    if (context.mounted) showOPToast(context, success ?? l.admSaved);
    return true;
  } catch (e) {
    if (context.mounted) {
      final denied = '$e'.contains('permission-denied');
      showOPToast(
        context,
        denied ? l.admErrorDeniedMessage : l.admErrorWithDetail('$e'),
        icon: OPIcons.info,
      );
    }
    return false;
  }
}

/// The five languages, in the panel's order, with short tab labels.
const adminLanguages = AppLanguage.values;

String languageShort(AppLanguage l) => switch (l) {
  AppLanguage.english => 'EN',
  AppLanguage.turkish => 'TR',
  AppLanguage.dari => 'دری',
  AppLanguage.pashto => 'پښتو',
  AppLanguage.arabic => 'AR',
};

/// A text in all five languages: `{en, tr, fa, ps, ar}`. Tabs show which
/// languages are still missing.
class I18nField extends StatefulWidget {
  const I18nField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.multiline = false,
    this.enabled = true,
    this.maxLength,
  });

  final String label;
  final Map<String, String> value;
  final ValueChanged<Map<String, String>> onChanged;
  final bool multiline;
  final bool enabled;
  final int? maxLength;

  @override
  State<I18nField> createState() => _I18nFieldState();
}

class _I18nFieldState extends State<I18nField> {
  var _tab = 0;
  late final _controllers = {
    for (final l in adminLanguages)
      l.code: TextEditingController(text: widget.value[l.code] ?? ''),
  };

  @override
  void didUpdateWidget(I18nField old) {
    super.didUpdateWidget(old);
    for (final l in adminLanguages) {
      final want = widget.value[l.code] ?? '';
      final c = _controllers[l.code]!;
      if (c.text != want) c.text = want;
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final lang = adminLanguages[_tab];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(widget.label, style: context.text.labelLarge),
        const SizedBox(height: OPSpace.sm),
        Wrap(
          spacing: OPSpace.xs,
          runSpacing: OPSpace.xs,
          children: [
            for (var i = 0; i < adminLanguages.length; i++)
              _LangTab(
                label: languageShort(adminLanguages[i]),
                selected: i == _tab,
                missing: (widget.value[adminLanguages[i].code] ?? '')
                    .trim()
                    .isEmpty,
                onTap: () => setState(() => _tab = i),
              ),
          ],
        ),
        const SizedBox(height: OPSpace.sm),
        TextField(
          key: ValueKey(lang.code),
          controller: _controllers[lang.code],
          enabled: widget.enabled,
          maxLength: widget.maxLength,
          minLines: widget.multiline ? 4 : 1,
          maxLines: widget.multiline ? 12 : 1,
          textDirection: lang.isRtl ? TextDirection.rtl : TextDirection.ltr,
          decoration: InputDecoration(
            hintText: '${widget.label} · ${lang.nativeName}',
            filled: true,
            fillColor: op.card,
          ),
          onChanged: (v) => widget.onChanged({...widget.value, lang.code: v}),
        ),
      ],
    );
  }
}

class _LangTab extends StatelessWidget {
  const _LangTab({
    required this.label,
    required this.selected,
    required this.missing,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool missing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Semantics(
      selected: selected,
      label: missing ? '$label, ${l.admMissing}' : label,
      button: true,
      excludeSemantics: true,
      child: OPChip(
        label: label,
        selected: selected,
        dense: true,
        icon: missing ? Icons.error_outline_rounded : null,
        onTap: onTap,
      ),
    );
  }
}

/// Read `{en, tr, ...}` from a document field.
Map<String, String> i18nOf(Object? raw) => {
  if (raw is Map)
    for (final e in raw.entries)
      if (e.key is String && e.value is String)
        e.key as String: e.value as String,
};

/// A labelled row in a form: label on top, [child] below.
class FieldBlock extends StatelessWidget {
  const FieldBlock({
    super.key,
    required this.label,
    required this.child,
    this.help,
  });
  final String label;
  final String? help;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(label, style: context.text.labelLarge),
      const SizedBox(height: OPSpace.sm),
      child,
      if (help != null) ...[
        const SizedBox(height: OPSpace.xs),
        Text(
          help!,
          style: context.text.bodySmall!.copyWith(color: context.op.muted),
        ),
      ],
    ],
  );
}

/// A plain text field bound to a value, for forms.
class PlainField extends StatefulWidget {
  const PlainField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.multiline = false,
    this.number = false,
    this.enabled = true,
    this.hint,
    this.help,
    this.ltr = false,
  });

  final String label;
  final String value;
  final ValueChanged<String> onChanged;
  final bool multiline;
  final bool number;
  final bool enabled;
  final String? hint;
  final String? help;

  /// Links, codes and ids read left to right in every language.
  final bool ltr;

  @override
  State<PlainField> createState() => _PlainFieldState();
}

class _PlainFieldState extends State<PlainField> {
  late final _c = TextEditingController(text: widget.value);

  @override
  void didUpdateWidget(PlainField old) {
    super.didUpdateWidget(old);
    if (widget.value != _c.text && widget.value != old.value) {
      _c.text = widget.value;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FieldBlock(
    label: widget.label,
    help: widget.help,
    child: TextField(
      controller: _c,
      enabled: widget.enabled,
      minLines: widget.multiline ? 3 : 1,
      maxLines: widget.multiline ? 10 : 1,
      textDirection: widget.ltr ? TextDirection.ltr : null,
      keyboardType: widget.number
          ? const TextInputType.numberWithOptions(decimal: true)
          : null,
      decoration: InputDecoration(
        hintText: widget.hint,
        filled: true,
        fillColor: context.op.card,
      ),
      onChanged: widget.onChanged,
    ),
  );
}

/// On/off with a label.
class ToggleField extends StatelessWidget {
  const ToggleField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.help,
  });

  final String label;
  final String? help;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => SwitchListTile.adaptive(
    contentPadding: EdgeInsets.zero,
    title: Text(label, style: context.text.bodyLarge),
    subtitle: help == null
        ? null
        : Text(
            help!,
            style: context.text.bodySmall!.copyWith(color: context.op.muted),
          ),
    value: value,
    activeThumbColor: context.op.primary,
    onChanged: onChanged,
  );
}

/// A drop-down bound to a value.
class SelectField<T> extends StatelessWidget {
  const SelectField({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final T? value;
  final List<(T, String)> options;
  final ValueChanged<T?>? onChanged;

  @override
  Widget build(BuildContext context) => FieldBlock(
    label: label,
    child: DropdownButtonFormField<T>(
      initialValue: options.any((o) => o.$1 == value) ? value : null,
      isExpanded: true,
      decoration: InputDecoration(filled: true, fillColor: context.op.card),
      items: [
        for (final (v, label) in options)
          DropdownMenuItem(value: v, child: Text(label)),
      ],
      onChanged: onChanged,
    ),
  );
}

/// A date (and time) picker button.
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.format,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final String Function(DateTime)? format;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return FieldBlock(
      label: label,
      child: Row(
        children: [
          Expanded(
            child: OPButton(
              label: value == null
                  ? l.admPickDate
                  : (format?.call(value!) ??
                        MaterialLocalizations.of(context)
                            .formatMediumDate(value!)),
              icon: Icons.event_outlined,
              variant: OPButtonVariant.secondary,
              compact: true,
              onPressed: () async {
                final now = DateTime.now();
                final picked = await showDatePicker(
                  context: context,
                  initialDate: value ?? now,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(now.year + 5),
                );
                if (picked != null) onChanged(picked);
              },
            ),
          ),
          if (value != null)
            OPIconButton(
              icon: OPIcons.close,
              tooltip: l.admClear,
              onPressed: () => onChanged(null),
            ),
        ],
      ),
    );
  }
}

/// Space between form fields.
const gapField = SizedBox(height: OPSpace.lg);
const gapSection = SizedBox(height: OPSpace.xl);

/// Two columns on wide screens, one on phones.
class FormColumns extends StatelessWidget {
  const FormColumns({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth < 640) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final ch in children) ...[ch, gapField],
            ],
          );
        }
        final w = (c.maxWidth - OPSpace.lg) / 2;
        return Wrap(
          spacing: OPSpace.lg,
          runSpacing: OPSpace.lg,
          children: [for (final ch in children) SizedBox(width: w, child: ch)],
        );
      },
    );
  }
}
