import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/motion.dart';
import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../l10n/l10n.dart';
import 'op_icons.dart';

/// Labelled text field. The label sits above the input; errors appear below
/// in coral. With [password] it gets a show / hide button.
class OPTextField extends StatefulWidget {
  const OPTextField({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.focusNode,
    this.errorText,
    this.password = false,
    this.prefixIcon,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.autofocus = false,
  });

  final String label;
  final String? hint;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? errorText;
  final bool password;
  final IconData? prefixIcon;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;
  final bool autofocus;

  @override
  State<OPTextField> createState() => _OPTextFieldState();
}

class _OPTextFieldState extends State<OPTextField> {
  bool _obscured = true;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Text(
            widget.label,
            style: context.text.labelMedium!.copyWith(
              color: op.ink,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: OPSpace.sm),
        // The visible label is above the field, so give the field itself the
        // accessible name.
        Semantics(
          label: widget.label,
          child: TextField(
            controller: widget.controller,
            focusNode: widget.focusNode,
            enabled: widget.enabled,
            autofocus: widget.autofocus,
            obscureText: widget.password && _obscured,
            enableSuggestions: !widget.password,
            autocorrect: !widget.password,
            keyboardType: widget.keyboardType,
            textInputAction: widget.textInputAction,
            autofillHints: widget.autofillHints,
            onChanged: widget.onChanged,
            onSubmitted: widget.onSubmitted,
            style: context.text.bodyMedium,
            decoration: InputDecoration(
              hintText: widget.hint,
              errorText: widget.errorText,
              errorMaxLines: 2,
              prefixIcon: widget.prefixIcon == null
                  ? null
                  : Icon(widget.prefixIcon, size: 20),
              suffixIcon: widget.password
                  ? IconButton(
                      tooltip: _obscured
                          ? context.l10n.commonShowPassword
                          : context.l10n.commonHidePassword,
                      onPressed: () => setState(() => _obscured = !_obscured),
                      icon: Icon(
                        _obscured ? OPIcons.eye : OPIcons.eyeOff,
                        size: 20,
                      ),
                    )
                  : null,
            ),
          ),
        ),
      ],
    );
  }
}

/// Pill-shaped search bar. Shows a clear button once there is text.
/// With [readOnly] it acts as a button that opens the search screen.
class OPSearchField extends StatefulWidget {
  const OPSearchField({
    super.key,
    this.controller,
    this.hint,
    this.onSubmitted,
    this.onChanged,
    this.onTap,
    this.readOnly = false,
    this.autofocus = false,
    this.height = 48,
  });

  final TextEditingController? controller;

  /// Defaults to "Search Amazon.com.tr, Trendyol and Shein".
  final String? hint;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final bool readOnly;
  final bool autofocus;
  final double height;

  @override
  State<OPSearchField> createState() => _OPSearchFieldState();
}

class _OPSearchFieldState extends State<OPSearchField> {
  TextEditingController? _own;
  TextEditingController get _controller =>
      widget.controller ?? (_own ??= TextEditingController());

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onText);
  }

  @override
  void didUpdateWidget(covariant OPSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _own)?.removeListener(_onText);
      _controller.addListener(_onText);
    }
  }

  void _onText() => setState(() {});

  @override
  void dispose() {
    _controller.removeListener(_onText);
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final pill = OutlineInputBorder(
      borderRadius: OPRadius.pillAll,
      borderSide: BorderSide(color: op.inputBorder),
    );

    return SizedBox(
      height: widget.height,
      child: Semantics(
        label: context.l10n.commonSearch,
        textField: !widget.readOnly,
        button: widget.readOnly,
        child: TextField(
          controller: _controller,
          readOnly: widget.readOnly,
          autofocus: widget.autofocus,
          onTap: widget.onTap,
          onChanged: widget.onChanged,
          onSubmitted: widget.onSubmitted,
          textInputAction: TextInputAction.search,
          style: context.text.bodyMedium,
          textAlignVertical: TextAlignVertical.center,
          inputFormatters: [LengthLimitingTextInputFormatter(80)],
          mouseCursor: widget.readOnly ? SystemMouseCursors.click : null,
          decoration: InputDecoration(
            hintText: widget.hint ?? context.l10n.commonSearchStoresHint,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 4,
              vertical: 0,
            ),
            prefixIcon: Padding(
              padding: const EdgeInsetsDirectional.only(start: 16, end: 8),
              child: Icon(OPIcons.search, size: 20, color: op.muted),
            ),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 44,
              minHeight: 44,
            ),
            suffixIcon: AnimatedSwitcher(
              duration: OPMotion.fast,
              child: _controller.text.isEmpty || widget.readOnly
                  ? const SizedBox.shrink(key: ValueKey('none'))
                  : IconButton(
                      key: const ValueKey('clear'),
                      tooltip: context.l10n.commonClearSearch,
                      onPressed: () {
                        _controller.clear();
                        widget.onChanged?.call('');
                      },
                      icon: Icon(OPIcons.close, size: 18, color: op.muted),
                    ),
            ),
            border: pill,
            enabledBorder: pill,
            focusedBorder: pill.copyWith(
              borderSide: BorderSide(color: op.primary, width: 1.5),
            ),
          ),
        ),
      ),
    );
  }
}
