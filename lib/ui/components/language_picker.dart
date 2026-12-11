import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/preferences.dart';
import '../../l10n/l10n.dart';
import 'buttons.dart';
import 'feedback.dart';
import 'op_icons.dart';

/// The app's language. Each language is listed in its own name, with the
/// English name underneath when it differs.
Future<void> showLanguagePicker(BuildContext context) {
  return showResponsiveSheet<void>(
    context,
    title: context.l10n.accountLanguage,
    builder: (c) => const _LanguagePicker(),
  );
}

/// A globe button that opens the language picker, for page headers.
class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context) {
    return OPIconButton(
      icon: OPIcons.language,
      tooltip: context.l10n.accountLanguage,
      onPressed: () => showLanguagePicker(context),
    );
  }
}

class _LanguagePicker extends ConsumerWidget {
  const _LanguagePicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(preferencesProvider).language;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final language in AppLanguage.values)
          ListTile(
            contentPadding: EdgeInsets.zero,
            selected: language == current,
            selectedColor: context.op.ink,
            leading: const Icon(OPIcons.language),
            title: Text(language.nativeName),
            subtitle: language.label == language.nativeName
                ? null
                : Text(language.label),
            trailing: language == current
                ? Icon(OPIcons.check, color: context.op.primary)
                : null,
            onTap: () {
              ref.read(preferencesProvider.notifier).setLanguage(language);
              Navigator.of(context).pop();
            },
          ),
      ],
    );
  }
}
