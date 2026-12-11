import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/motion.dart';
import '../../app/router.dart';
import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../ui/components/components.dart';
import 'gallery_catalog_sections.dart';

/// Living style guide: every reusable component in every state.
class GalleryScreen extends ConsumerStatefulWidget {
  const GalleryScreen({super.key});

  @override
  ConsumerState<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends ConsumerState<GalleryScreen> {
  // Buttons
  OPButtonState _buttonState = OPButtonState.idle;

  // Chips and toggles
  final _categories = const [
    'All',
    'Women',
    'Men',
    'Watches',
    'Beauty',
    'Home',
    'Tech',
  ];
  String _category = 'All';
  final _removable = ['Linen shirt', 'Wide trousers', 'White sneakers'];
  int _toggle = 0;
  int _tab = 0;

  // Inputs
  final _passwordShake = GlobalKey<ShakeState>();
  final _password = TextEditingController();
  String? _passwordError;

  // Cards
  int _selectedCard = 1;

  // Rows
  bool _alerts = true;

  // Motion
  double _total = 249;
  int _replay = 0;
  late final DateTime _dealEnds = DateTime.now().add(
    const Duration(hours: 3, minutes: 12, seconds: 40),
  );

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _runButtonDemo() async {
    setState(() => _buttonState = OPButtonState.loading);
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    setState(() => _buttonState = OPButtonState.success);
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    if (!mounted) return;
    setState(() => _buttonState = OPButtonState.idle);
  }

  void _checkPassword() {
    if (_password.text.length < 8) {
      setState(() => _passwordError = 'Use at least 8 characters.');
      _passwordShake.currentState?.shake();
    } else {
      setState(() => _passwordError = null);
      showOPToast(context, 'Password looks good');
    }
  }

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              toolbarHeight: 72,
              automaticallyImplyLeading: false,
              titleSpacing: 0,
              shape: Border(bottom: BorderSide(color: op.border)),
              title: PageContainer(
                child: Row(
                  children: [
                    const Flexible(child: OPLogo(size: 24)),
                    const SizedBox(width: OPSpace.md),
                    if (!context.isMobile)
                      Text('Components', style: context.text.bodySmall),
                    const Spacer(),
                    OPIconButton(
                      icon: isDark ? OPIcons.lightMode : OPIcons.darkMode,
                      tooltip: isDark
                          ? 'Switch to light mode'
                          : 'Switch to dark mode',
                      onPressed: () =>
                          ref.read(themeModeProvider.notifier).toggle(),
                    ),
                    if (context.isMobile)
                      OPIconButton(
                        icon: OPIcons.home,
                        tooltip: 'Home',
                        onPressed: () => context.go(Routes.home),
                      )
                    else
                      OPButton(
                        label: 'Home',
                        variant: OPButtonVariant.ghost,
                        compact: true,
                        onPressed: () => context.go(Routes.home),
                      ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: PageContainer(
                padding: const EdgeInsets.symmetric(vertical: OPSpace.xxxl),
                child: StaggeredList(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: OPSpace.huge,
                  maxStaggered: 4,
                  children: [
                    _intro(context),
                    _section(
                      'The 2D model',
                      'Four layers on one canvas: body, bottoms, tops, shoes. Tap a piece to put it on, tap again to take it off.',
                      const ModelPlayground(),
                    ),
                    _section(
                      'Product art',
                      'All 30 mock products, drawn on the soft tint. Clothing reuses the model’s garments.',
                      const ProductArtGrid(),
                    ),
                    _section(
                      'Colour',
                      'Coral for actions and selection, charcoal for weight, warm neutrals for everything else.',
                      _colours(context),
                    ),
                    _section(
                      'Typography',
                      'Fraunces 400 for headings, Inter for everything you read and press.',
                      _type(context),
                    ),
                    _section(
                      'Buttons',
                      'Pill shaped, 52px for main actions and 44px minimum everywhere. Press the coral one.',
                      _buttons(context),
                    ),
                    _section(
                      'Chips, toggles and tabs',
                      'Selection is always coral. Toggles slide; underlines glide.',
                      _chips(context),
                    ),
                    _section(
                      'Inputs',
                      'Labels sit above. Try a short password and submit.',
                      _inputs(context),
                    ),
                    _section(
                      'Cards',
                      'Hover to lift, press to settle, tap to select.',
                      _cards(context),
                    ),
                    _section(
                      'Commerce',
                      'Store, price, rating and status at a glance.',
                      _commerce(context),
                    ),
                    _section(
                      'Rows and groups',
                      'Settings rows grow on mobile for easy tapping.',
                      _rows(context),
                    ),
                    _section(
                      'Feedback',
                      'Toasts, dialogs that become sheets on mobile, and an empty state.',
                      _feedback(context),
                    ),
                    _section(
                      'Motion',
                      'Fades, staggers, counters, loading and countdowns. Reduced motion falls back to fades.',
                      _motion(context),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------

  Widget _intro(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Eyebrow('OnePress design system'),
        const SizedBox(height: OPSpace.md),
        Semantics(
          header: true,
          child: Text('Components', style: context.pageTitleStyle),
        ),
        const SizedBox(height: OPSpace.md),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Text(
            'Every building block used across OnePress, live and interactive. '
            'Toggle dark mode in the top bar to see both themes.',
            style: context.text.bodyLarge!.copyWith(color: context.op.muted),
          ),
        ),
      ],
    );
  }

  Widget _section(String title, String subtitle, Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: title, subtitle: subtitle),
        const SizedBox(height: OPSpace.xl),
        child,
      ],
    );
  }

  Widget _colours(BuildContext context) {
    const swatches = <(String, String, Color)>[
      ('Coral', '#D63A24', OPColors.coral),
      ('Coral hover', '#B02E1B', OPColors.coralHover),
      ('Charcoal', '#1E1E1E', OPColors.charcoal),
      ('Background', '#FAF8F6', OPColors.background),
      ('Card', '#FFFFFF', OPColors.card),
      ('Soft tint', '#FFE9E4', OPColors.tint),
      ('Border', '#EAE4DE', OPColors.border),
      ('Input border', '#DDD5CE', OPColors.inputBorder),
      ('Muted', '#6B665C', OPColors.muted),
      ('Stars', '#B9800F', OPColors.star),
      ('Dark background', '#161816', OPColors.darkBackground),
      ('Dark card', '#222523', OPColors.darkCard),
      ('Dark text', '#F2EEE4', OPColors.darkText),
      ('Dark muted', '#A8A59C', OPColors.darkMuted),
      ('Dark primary', '#FF8A75', OPColors.darkPrimary),
    ];
    const skins = <(String, String, Color)>[
      ('Light', '#F3D7C2', OPColors.skinLight),
      ('Light medium', '#E2B596', OPColors.skinLightMedium),
      ('Medium', '#C68E69', OPColors.skinMedium),
      ('Medium deep', '#93603F', OPColors.skinMediumDeep),
      ('Deep', '#5E3B26', OPColors.skinDeep),
    ];

    Widget swatch((String, String, Color) s) => SizedBox(
      width: 132,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 64,
            decoration: BoxDecoration(
              color: s.$3,
              borderRadius: OPRadius.cardAll,
              border: Border.all(color: context.op.border),
            ),
          ),
          const SizedBox(height: OPSpace.sm),
          Text(s.$1, style: context.text.labelMedium),
          Text(s.$2, style: context.text.bodySmall),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: OPSpace.lg,
          runSpacing: OPSpace.lg,
          children: swatches.map(swatch).toList(),
        ),
        const SizedBox(height: OPSpace.xl),
        const Eyebrow('Model skin tones'),
        const SizedBox(height: OPSpace.md),
        Wrap(
          spacing: OPSpace.lg,
          runSpacing: OPSpace.lg,
          children: skins.map(swatch).toList(),
        ),
      ],
    );
  }

  Widget _type(BuildContext context) {
    final t = context.text;
    final muted = t.bodySmall!;
    Widget row(String name, Widget sample) => Padding(
      padding: const EdgeInsets.only(bottom: OPSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: muted),
          const SizedBox(height: 6),
          sample,
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        row(
          'Page title · Fraunces 56 / 34 mobile',
          Text(
            'Your whole look, one press away.',
            style: context.pageTitleStyle,
          ),
        ),
        row(
          'Section title · Fraunces 34 / 26 mobile',
          Text('Trending this week', style: context.sectionTitleStyle),
        ),
        row(
          'Body · Inter 15',
          Text(
            'Search Amazon.com.tr, Trendyol and Shein in one place and buy through each store.',
            style: t.bodyLarge,
          ),
        ),
        row(
          'Button · Inter 15 / 600',
          Text('Buy the whole look', style: t.labelLarge),
        ),
        row('Label · Inter 12 uppercase', const Eyebrow('Flash deals')),
      ],
    );
  }

  Widget _buttons(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: OPSpace.md,
          runSpacing: OPSpace.md,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            OPButton(
              label: 'Buy the whole look',
              icon: OPIcons.bag,
              state: _buttonState,
              onPressed: _runButtonDemo,
            ),
            OPButton(
              label: 'Try it on the model',
              variant: OPButtonVariant.secondary,
              icon: OPIcons.outfit,
              onPressed: () {},
            ),
            OPButton(
              label: 'Compare now',
              variant: OPButtonVariant.dark,
              trailingIcon: OPIcons.forward,
              onPressed: () {},
            ),
            OPButton(
              label: 'See all',
              variant: OPButtonVariant.ghost,
              onPressed: () {},
            ),
            const OPButton(label: 'Disabled', onPressed: null),
            OPButton(label: 'Compact', compact: true, onPressed: () {}),
          ],
        ),
        const SizedBox(height: OPSpace.xl),
        Container(
          padding: const EdgeInsets.all(OPSpace.xl),
          decoration: BoxDecoration(
            color: context.op.charcoal,
            borderRadius: OPRadius.panelAll,
          ),
          child: Wrap(
            spacing: OPSpace.md,
            runSpacing: OPSpace.md,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OPButton(label: 'Buy the look', onPressed: () {}),
              OPButton(
                label: 'Browse',
                variant: OPButtonVariant.secondaryOnDark,
                onPressed: () {},
              ),
              OPIconButton(
                icon: OPIcons.saved,
                tooltip: 'Save',
                onDark: true,
                onPressed: () {},
              ),
            ],
          ),
        ),
        const SizedBox(height: OPSpace.xl),
        Wrap(
          spacing: OPSpace.sm,
          runSpacing: OPSpace.sm,
          children: [
            OPIconButton(
              icon: OPIcons.bell,
              tooltip: 'Notifications',
              showDot: true,
              onPressed: () {},
            ),
            OPIconButton(
              icon: OPIcons.saved,
              selectedIcon: OPIcons.savedFilled,
              tooltip: 'Saved',
              selected: true,
              onPressed: () {},
            ),
            OPIconButton(
              icon: OPIcons.bag,
              tooltip: 'Bag, 3 items',
              badgeCount: 3,
              onPressed: () {},
            ),
            OPIconButton(
              icon: OPIcons.shuffle,
              tooltip: 'Shuffle',
              filled: true,
              onPressed: () {},
            ),
            OPIconButton(
              icon: OPIcons.account,
              tooltip: 'Account',
              filled: true,
              onPressed: () {},
            ),
          ],
        ),
      ],
    );
  }

  Widget _chips(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: OPSpace.sm,
          runSpacing: OPSpace.sm,
          children: [
            for (final c in _categories)
              OPChip(
                label: c,
                selected: c == _category,
                onTap: () => setState(() => _category = c),
              ),
          ],
        ),
        const SizedBox(height: OPSpace.lg),
        Wrap(
          spacing: OPSpace.sm,
          runSpacing: OPSpace.sm,
          children: [
            for (final piece in _removable)
              OPChip(
                label: piece,
                dense: true,
                onRemove: () => setState(() => _removable.remove(piece)),
              ),
            if (_removable.isEmpty)
              OPChip(
                label: 'Reset pieces',
                icon: OPIcons.shuffle,
                dense: true,
                onTap: () => setState(
                  () => _removable.addAll([
                    'Linen shirt',
                    'Wide trousers',
                    'White sneakers',
                  ]),
                ),
              ),
          ],
        ),
        const SizedBox(height: OPSpace.xl),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: SlidingToggle(
            options: const ['Log in', 'Create account'],
            selectedIndex: _toggle,
            onChanged: (i) => setState(() => _toggle = i),
          ),
        ),
        const SizedBox(height: OPSpace.xl),
        UnderlineTabs(
          tabs: const ['Details', 'Reviews', 'Specs'],
          selectedIndex: _tab,
          onChanged: (i) => setState(() => _tab = i),
        ),
        const SizedBox(height: OPSpace.lg),
        AnimatedSwitcher(
          duration: OPMotion.medium,
          child: Text(
            const [
              'Relaxed linen shirt with a camp collar and a soft, washed finish.',
              '4.6 out of 5 from 1,203 reviews across all three stores.',
              '100% linen · Machine wash cold · Imported',
            ][_tab],
            key: ValueKey(_tab),
            style: context.text.bodyMedium!.copyWith(color: context.op.muted),
          ),
        ),
      ],
    );
  }

  Widget _inputs(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const OPSearchField(),
          const SizedBox(height: OPSpace.xl),
          const OPTextField(
            label: 'Email',
            hint: 'you@example.com',
            prefixIcon: OPIcons.mail,
            keyboardType: TextInputType.emailAddress,
            autofillHints: [AutofillHints.email],
          ),
          const SizedBox(height: OPSpace.lg),
          Shake(
            key: _passwordShake,
            child: OPTextField(
              label: 'Password',
              hint: 'At least 8 characters',
              prefixIcon: OPIcons.lock,
              password: true,
              controller: _password,
              errorText: _passwordError,
              onSubmitted: (_) => _checkPassword(),
            ),
          ),
          const SizedBox(height: OPSpace.lg),
          OPButton(
            label: 'Check password',
            onPressed: _checkPassword,
            expand: true,
          ),
          const SizedBox(height: OPSpace.lg),
          const OrDivider(),
        ],
      ),
    );
  }

  Widget _cards(BuildContext context) {
    const items = [
      ('Tops', 'Linen shirt', 189.0),
      ('Bottoms', 'Wide trousers', 229.0),
      ('Shoes', 'Court sneakers', 319.0),
    ];
    return Wrap(
      spacing: OPSpace.lg,
      runSpacing: OPSpace.lg,
      children: [
        for (var i = 0; i < items.length; i++)
          SizedBox(
            width: 240,
            child: Stack(
              children: [
                OPCard(
                  selected: _selectedCard == i,
                  semanticLabel:
                      '${items[i].$1}: ${items[i].$2}, ${OPFormat.price(items[i].$3)}',
                  onTap: () => setState(() => _selectedCard = i),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 120,
                        decoration: BoxDecoration(
                          color: context.op.tint,
                          borderRadius: OPRadius.mediumAll,
                        ),
                        child: Center(
                          child: Icon(
                            OPIcons.outfit,
                            size: 40,
                            color: context.op.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: OPSpace.md),
                      Eyebrow(items[i].$1),
                      const SizedBox(height: 4),
                      Text(items[i].$2, style: context.text.titleSmall),
                      const SizedBox(height: 4),
                      PriceText(price: items[i].$3, size: PriceSize.small),
                    ],
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: SelectedTick(visible: _selectedCard == i),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _commerce(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Wrap(
          spacing: OPSpace.sm,
          runSpacing: OPSpace.sm,
          children: [
            StoreBadge(store: 'Amazon.com.tr'),
            StoreBadge(store: 'Trendyol'),
            StoreBadge(store: 'Shein', highlight: true),
          ],
        ),
        const SizedBox(height: OPSpace.lg),
        const PriceText(price: 189, originalPrice: 239, size: PriceSize.large),
        const SizedBox(height: OPSpace.sm),
        const PriceText(price: 74.5),
        const SizedBox(height: OPSpace.lg),
        const RatingStars(rating: 4.6, count: 1203),
        const SizedBox(height: OPSpace.lg),
        const Wrap(
          spacing: OPSpace.sm,
          runSpacing: OPSpace.sm,
          children: [
            OPBadge(label: 'Price dropped', icon: OPIcons.priceDrop),
            OPBadge(label: '-20%', tone: OPBadgeTone.coral),
            OPBadge(label: 'Cheapest', tone: OPBadgeTone.tint),
            OPBadge(label: 'On 3 stores', tone: OPBadgeTone.outline),
          ],
        ),
      ],
    );
  }

  Widget _rows(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              OPAvatar(name: 'Layla Haddad'),
              SizedBox(width: OPSpace.lg),
              OPAvatar(name: 'Omar', size: 44),
            ],
          ),
          const SizedBox(height: OPSpace.xl),
          SettingsGroup(
            title: 'Account',
            children: [
              SettingsRow(
                icon: OPIcons.details,
                title: 'Personal details',
                subtitle: 'Name, email, password',
                onTap: () {},
              ),
              SettingsRow(
                icon: OPIcons.store,
                title: 'Preferred stores',
                subtitle: 'Amazon.com.tr, Trendyol, Shein',
                onTap: () {},
              ),
              SwitchRow(
                icon: OPIcons.alerts,
                title: 'Price-drop alerts',
                subtitle: 'We’ll tell you when saved items get cheaper',
                value: _alerts,
                onChanged: (v) => setState(() => _alerts = v),
              ),
              SwitchRow(
                icon: OPIcons.darkMode,
                title: 'Dark mode',
                value: ref.watch(themeModeProvider) == ThemeMode.dark,
                onChanged: (v) =>
                    ref.read(themeModeProvider.notifier).setDark(v),
              ),
              SettingsRow(
                icon: OPIcons.logout,
                title: 'Log out',
                destructive: true,
                onTap: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _feedback(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: OPSpace.md,
          runSpacing: OPSpace.md,
          children: [
            OPButton(
              label: 'Save look',
              variant: OPButtonVariant.secondary,
              icon: OPIcons.bookmark,
              onPressed: () =>
                  showOPToast(context, 'Look saved to your collection'),
            ),
            OPButton(
              label: 'Open dialog / sheet',
              variant: OPButtonVariant.secondary,
              onPressed: () => showResponsiveSheet<void>(
                context,
                title: 'Buy the whole look',
                builder: (c) => Text(
                  'Each piece opens on its own store. On a phone this is a bottom sheet; on a larger screen, a dialog.',
                  style: c.text.bodyMedium!.copyWith(color: c.op.muted),
                ),
                footerBuilder: (c) => OPButton(
                  label: 'Got it',
                  expand: true,
                  onPressed: () => Navigator.of(c).pop(),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: OPSpace.xxl),
        OPCard(
          padding: const EdgeInsets.symmetric(
            vertical: OPSpace.xxxl,
            horizontal: OPSpace.xl,
          ),
          child: EmptyState(
            icon: OPIcons.saved,
            title: 'Nothing saved yet',
            message: 'Tap the heart on anything you like and it will wait for you here.',
            actionLabel: 'Start browsing',
            onAction: () => context.go(Routes.home),
          ),
        ),
      ],
    );
  }

  Widget _motion(BuildContext context) {
    final t = context.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            OPIconButton(
              icon: OPIcons.remove,
              tooltip: 'Remove \$120',
              filled: true,
              onPressed: () =>
                  setState(() => _total = (_total - 120).clamp(0, 99999)),
            ),
            const SizedBox(width: OPSpace.md),
            AnimatedCounter(
              value: _total,
              semanticsPrefix: 'Total',
              style: t.titleLarge!.copyWith(fontSize: OPFontSize.panelTitle),
            ),
            const SizedBox(width: OPSpace.md),
            OPIconButton(
              icon: OPIcons.add,
              tooltip: 'Add \$189',
              filled: true,
              onPressed: () => setState(() => _total += 189),
            ),
          ],
        ),
        const SizedBox(height: OPSpace.xl),
        Wrap(
          spacing: OPSpace.lg,
          runSpacing: OPSpace.lg,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Eyebrow('Flash deals end in'),
            RollingCountdown(endsAt: _dealEnds),
          ],
        ),
        const SizedBox(height: OPSpace.xl),
        OPButton(
          label: 'Replay entrance and loading',
          variant: OPButtonVariant.secondary,
          icon: OPIcons.shuffle,
          compact: true,
          onPressed: () => setState(() => _replay++),
        ),
        const SizedBox(height: OPSpace.lg),
        KeyedSubtree(
          key: ValueKey(_replay),
          child: ShimmerReveal(
            placeholder: _skeletonRow(),
            child: _tileRow(context),
          ),
        ),
      ],
    );
  }

  Widget _skeletonRow() {
    return Wrap(
      spacing: OPSpace.lg,
      runSpacing: OPSpace.lg,
      children: [
        for (var i = 0; i < 4; i++)
          const SizedBox(
            width: 150,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(height: 120, radius: OPRadius.card),
                SizedBox(height: 10),
                SkeletonBox(width: 110),
                SizedBox(height: 6),
                SkeletonBox(width: 70),
              ],
            ),
          ),
      ],
    );
  }

  Widget _tileRow(BuildContext context) {
    const names = [
      'Linen shirt',
      'Pleated skirt',
      'Suede boots',
      'Ribbed knit',
    ];
    return Wrap(
      spacing: OPSpace.lg,
      runSpacing: OPSpace.lg,
      children: [
        for (var i = 0; i < names.length; i++)
          FadeSlideIn(
            delay: StaggeredList.delayFor(i),
            child: SizedBox(
              width: 150,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 120,
                    decoration: BoxDecoration(
                      color: context.op.tint,
                      borderRadius: OPRadius.cardAll,
                    ),
                    child: Center(
                      child: Icon(
                        OPIcons.outfit,
                        color: context.op.primary,
                        size: 34,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(names[i], style: context.text.titleSmall),
                  const SizedBox(height: 2),
                  PriceText(price: 99.0 + i * 40, size: PriceSize.small),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
