import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../data/auth.dart';
import '../../data/models/store.dart';
import '../../data/preferences.dart';
import '../../l10n/l10n.dart';
import '../../ui/components/components.dart';

/// Name and email, with validation.
Future<void> showPersonalDetails(
  BuildContext context, {
  required String name,
  required String email,
}) {
  return showResponsiveSheet<void>(
    context,
    title: context.l10n.accountPersonalDetails,
    builder: (c) => _PersonalDetailsForm(name: name, email: email),
  );
}

class _PersonalDetailsForm extends ConsumerStatefulWidget {
  const _PersonalDetailsForm({required this.name, required this.email});

  final String name;
  final String email;

  @override
  ConsumerState<_PersonalDetailsForm> createState() =>
      _PersonalDetailsFormState();
}

class _PersonalDetailsFormState extends ConsumerState<_PersonalDetailsForm> {
  late final _name = TextEditingController(text: widget.name);
  late final _email = TextEditingController(text: widget.email);
  final _shake = GlobalKey<ShakeState>();
  String? _nameError;
  String? _emailError;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  void _save() {
    setState(() {
      final l = context.l10n;
      _nameError = AuthValidators.name(_name.text, l10n: l);
      _emailError = AuthValidators.email(_email.text, l10n: l);
    });
    if (_nameError != null || _emailError != null) {
      _shake.currentState?.shake();
      return;
    }
    ref
        .read(preferencesProvider.notifier)
        .setDetails(name: _name.text, email: _email.text);
    final updated = context.l10n.accountDetailsUpdated;
    Navigator.of(context).pop();
    showOPToast(context, updated);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Shake(
      key: _shake,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OPTextField(
            label: l.accountName,
            controller: _name,
            prefixIcon: OPIcons.person,
            errorText: _nameError,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.name],
          ),
          const SizedBox(height: OPSpace.lg),
          OPTextField(
            label: l.accountEmail,
            controller: _email,
            prefixIcon: OPIcons.mail,
            errorText: _emailError,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: OPSpace.xl),
          OPButton(label: l.accountSaveChanges, expand: true, onPressed: _save),
        ],
      ),
    );
  }
}

/// Asks a guest who turns on price-drop alerts where to send them: log in,
/// or leave an email. Alerts turn on only once an email is saved.
Future<void> showPriceAlertSignUp(BuildContext context) {
  return showResponsiveSheet<void>(
    context,
    title: context.l10n.accountPriceDropAlerts,
    builder: (c) => const _PriceAlertSignUp(),
  );
}

class _PriceAlertSignUp extends ConsumerStatefulWidget {
  const _PriceAlertSignUp();

  @override
  ConsumerState<_PriceAlertSignUp> createState() => _PriceAlertSignUpState();
}

class _PriceAlertSignUpState extends ConsumerState<_PriceAlertSignUp> {
  final _email = TextEditingController();
  final _shake = GlobalKey<ShakeState>();
  String? _emailError;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _save() {
    final l = context.l10n;
    setState(() => _emailError = AuthValidators.email(_email.text, l10n: l));
    if (_emailError != null) {
      _shake.currentState?.shake();
      return;
    }
    ref.read(preferencesProvider.notifier)
      ..setEmail(_email.text)
      ..setPriceAlerts(true);
    final done = l.accountPriceDropAlertsOn;
    Navigator.of(context).pop();
    showOPToast(context, done, icon: OPIcons.alerts);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Shake(
      key: _shake,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.accountAlertsNeedEmail,
            style: context.text.bodyMedium!.copyWith(color: context.op.muted),
          ),
          const SizedBox(height: OPSpace.lg),
          OPTextField(
            label: l.accountEmail,
            controller: _email,
            prefixIcon: OPIcons.mail,
            errorText: _emailError,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: OPSpace.xl),
          OPButton(
            label: l.accountAlertsTurnOn,
            expand: true,
            onPressed: _save,
          ),
          const SizedBox(height: OPSpace.sm),
          OPButton(
            label: l.accountAlertsLogIn,
            variant: OPButtonVariant.secondary,
            expand: true,
            onPressed: () {
              final router = GoRouter.of(context);
              Navigator.of(context).pop();
              router.go(Routes.login);
            },
          ),
        ],
      ),
    );
  }
}

/// Clothing and shoe sizes, used to pre-select sizes on product pages.
Future<void> showSizePreferences(BuildContext context) {
  return showResponsiveSheet<void>(
    context,
    title: context.l10n.accountPreferences,
    builder: (c) => const _SizePreferences(),
  );
}

class _SizePreferences extends ConsumerWidget {
  const _SizePreferences();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final prefs = ref.watch(preferencesProvider);
    final controller = ref.read(preferencesProvider.notifier);

    Widget group(
      String title,
      List<String> options,
      String selected,
      ValueChanged<String> onTap,
    ) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Eyebrow(title),
          const SizedBox(height: OPSpace.sm),
          Wrap(
            spacing: OPSpace.sm,
            runSpacing: OPSpace.sm,
            children: [
              for (final o in options)
                OPChip(
                  label: o,
                  selected: o == selected,
                  semanticLabel: '$title $o',
                  onTap: () => onTap(o),
                ),
            ],
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l.accountSizesIntro,
          style: context.text.bodyMedium!.copyWith(color: context.op.muted),
        ),
        const SizedBox(height: OPSpace.xl),
        group(
          l.accountClothingSize,
          clothingSizes,
          prefs.clothingSize,
          (s) => controller.setSizes(clothing: s),
        ),
        const SizedBox(height: OPSpace.xl),
        group(
          l.accountShoeSize,
          shoeSizes,
          prefs.shoeSize,
          (s) => controller.setSizes(shoe: s),
        ),
      ],
    );
  }
}

/// Which of the three stores to search.
Future<void> showPreferredStores(BuildContext context) {
  return showResponsiveSheet<void>(
    context,
    title: context.l10n.accountPreferredStores,
    builder: (c) => const _PreferredStores(),
  );
}

class _PreferredStores extends ConsumerWidget {
  const _PreferredStores();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stores = ref.watch(preferencesProvider).stores;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.l10n.accountStoresIntro,
          style: context.text.bodyMedium!.copyWith(color: context.op.muted),
        ),
        const SizedBox(height: OPSpace.md),
        for (final store in Store.values)
          CheckboxListTile(
            value: stores.contains(store),
            controlAffinity: ListTileControlAffinity.trailing,
            contentPadding: EdgeInsets.zero,
            secondary: const Icon(OPIcons.store),
            title: Text(store.label),
            onChanged: (_) {
              final ok = ref
                  .read(preferencesProvider.notifier)
                  .toggleStore(store);
              if (!ok) {
                showOPToast(
                  context,
                  context.l10n.accountKeepOneStore,
                  icon: OPIcons.info,
                );
              }
            },
          ),
      ],
    );
  }
}

/// Answers to common questions.
Future<void> showHelp(BuildContext context) {
  return showResponsiveSheet<void>(
    context,
    title: context.l10n.accountHelp,
    builder: (c) => const _Help(),
  );
}

class _Help extends StatelessWidget {
  const _Help();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final faqs = [
      (l.accountFaqPayQuestion, l.accountFaqPayAnswer),
      (l.accountFaqMoneyQuestion, l.accountFaqMoneyAnswer),
      (l.accountFaqAlertsQuestion, l.accountFaqAlertsAnswer),
      (l.accountFaqReturnsQuestion, l.accountFaqReturnsAnswer),
    ];
    return Column(
      children: [
        for (final (q, a) in faqs)
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            childrenPadding: const EdgeInsetsDirectional.only(
              bottom: OPSpace.lg,
            ),
            shape: const Border(),
            collapsedShape: const Border(),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            title: Text(
              q,
              style: context.text.bodyMedium!.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            children: [
              Text(
                a,
                style: context.text.bodyMedium!.copyWith(
                  color: context.op.muted,
                ),
              ),
            ],
          ),
      ],
    );
  }
}
