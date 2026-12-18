import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../data/local_store.dart';
import '../../data/preferences.dart';
import '../../l10n/l10n.dart';
import '../../ui/components/components.dart';
import '../core/admin_session.dart';
import '../core/roles.dart';
import 'widgets.dart';

/// One sidebar entry.
class AdminNavItem {
  const AdminNavItem(this.path, this.icon, this.area, this.label);
  final String path;
  final IconData icon;
  final AdminArea area;
  final String Function(AppLocalizations) label;
}

class AdminNavGroup {
  const AdminNavGroup(this.label, this.items);
  final String Function(AppLocalizations) label;
  final List<AdminNavItem> items;
}

final adminNav = <AdminNavGroup>[
  AdminNavGroup((l) => l.admNavOverview, [
    AdminNavItem(
      '/admin',
      Icons.space_dashboard_outlined,
      AdminArea.dashboard,
      (l) => l.admNavDashboard,
    ),
    AdminNavItem(
      '/admin/reports',
      Icons.insights_outlined,
      AdminArea.reports,
      (l) => l.admNavReports,
    ),
  ]),
  AdminNavGroup((l) => l.admNavCatalog, [
    AdminNavItem(
      '/admin/products',
      Icons.inventory_2_outlined,
      AdminArea.products,
      (l) => l.admNavProducts,
    ),
    AdminNavItem(
      '/admin/categories',
      Icons.account_tree_outlined,
      AdminArea.catalog,
      (l) => l.admNavCategories,
    ),
    AdminNavItem(
      '/admin/collections',
      Icons.collections_bookmark_outlined,
      AdminArea.catalog,
      (l) => l.admNavCollections,
    ),
    AdminNavItem(
      '/admin/brands',
      Icons.workspace_premium_outlined,
      AdminArea.catalog,
      (l) => l.admNavBrands,
    ),
  ]),
  AdminNavGroup((l) => l.admNavContent, [
    AdminNavItem(
      '/admin/home',
      Icons.home_outlined,
      AdminArea.content,
      (l) => l.admNavHome,
    ),
    AdminNavItem(
      '/admin/pages',
      Icons.article_outlined,
      AdminArea.content,
      (l) => l.admNavPages,
    ),
    AdminNavItem(
      '/admin/seo',
      Icons.travel_explore_outlined,
      AdminArea.content,
      (l) => l.admNavSeo,
    ),
    AdminNavItem(
      '/admin/translations',
      Icons.translate_rounded,
      AdminArea.translations,
      (l) => l.admNavTranslations,
    ),
  ]),
  AdminNavGroup((l) => l.admNavMarketing, [
    AdminNavItem(
      '/admin/coupons',
      Icons.local_offer_outlined,
      AdminArea.marketing,
      (l) => l.admNavCoupons,
    ),
    AdminNavItem(
      '/admin/campaigns',
      Icons.campaign_outlined,
      AdminArea.marketing,
      (l) => l.admNavCampaigns,
    ),
    AdminNavItem(
      '/admin/newsletter',
      Icons.mark_email_read_outlined,
      AdminArea.newsletter,
      (l) => l.admNavNewsletter,
    ),
    AdminNavItem(
      '/admin/notifications',
      Icons.notifications_active_outlined,
      AdminArea.marketing,
      (l) => l.admNavNotifications,
    ),
  ]),
  AdminNavGroup((l) => l.admNavStoresGroup, [
    AdminNavItem(
      '/admin/stores',
      Icons.storefront_outlined,
      AdminArea.stores,
      (l) => l.admNavStores,
    ),
    AdminNavItem(
      '/admin/earnings',
      Icons.payments_outlined,
      AdminArea.earnings,
      (l) => l.admNavEarnings,
    ),
    AdminNavItem(
      '/admin/sync',
      Icons.sync_rounded,
      AdminArea.stores,
      (l) => l.admNavSyncLogs,
    ),
  ]),
  AdminNavGroup((l) => l.admNavPeople, [
    AdminNavItem(
      '/admin/users',
      Icons.people_outline_rounded,
      AdminArea.users,
      (l) => l.admNavUsers,
    ),
    AdminNavItem(
      '/admin/logins',
      Icons.login_rounded,
      AdminArea.security,
      (l) => l.admNavLogins,
    ),
    AdminNavItem(
      '/admin/support',
      Icons.support_agent_outlined,
      AdminArea.support,
      (l) => l.admNavSupport,
    ),
    AdminNavItem(
      '/admin/team',
      Icons.admin_panel_settings_outlined,
      AdminArea.team,
      (l) => l.admNavTeam,
    ),
  ]),
  AdminNavGroup((l) => l.admNavSystem, [
    AdminNavItem(
      '/admin/settings',
      Icons.settings_outlined,
      AdminArea.settings,
      (l) => l.admNavSettings,
    ),
    AdminNavItem(
      '/admin/audit',
      Icons.policy_outlined,
      AdminArea.audit,
      (l) => l.admNavAudit,
    ),
  ]),
];

/// Sidebar + top bar around every admin page. The sidebar collapses to
/// icons on tablets and becomes a drawer on phones; in Arabic it sits
/// on the right.
class AdminShell extends ConsumerStatefulWidget {
  const AdminShell({
    super.key,
    required this.session,
    required this.location,
    required this.child,
  });

  final AdminSession session;
  final Uri location;
  final Widget child;

  @override
  ConsumerState<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends ConsumerState<AdminShell> {
  static final _started = <String>{};
  late final AdminIdleGuard _idle;
  bool? _collapsed;

  @override
  void initState() {
    super.initState();
    _idle = AdminIdleGuard(ref.read(localStoreProvider), _timedOut);
    if (_idle.expiredSinceLastVisit && !_started.contains(widget.session.uid)) {
      // Came back after more than 30 minutes away: sign in again.
      WidgetsBinding.instance.addPostFrameCallback((_) => _timedOut());
      return;
    }
    _idle.start();
    HardwareKeyboard.instance.addHandler(_onKey);
    if (_started.add(widget.session.uid)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          unawaited(
            ref.read(adminAuthProvider).startSession(deviceKind(context)),
          );
        }
      });
    }
  }

  bool _onKey(KeyEvent _) {
    _idle.activity();
    return false;
  }

  void _timedOut() {
    _started.remove(widget.session.uid);
    _idle.clear();
    ref.read(adminAuthProvider).signOut();
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (mounted && messenger != null) {
      showOPToast(context, context.l10n.admSignedOutIdle, icon: OPIcons.lock);
    }
  }

  @override
  void dispose() {
    _idle.stop();
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mobile = context.isMobile;
    final collapsed = _collapsed ?? context.isTablet;
    final sidebar = _Sidebar(
      session: widget.session,
      location: widget.location.path,
      collapsed: !mobile && collapsed,
      onToggle: mobile ? null : () => setState(() => _collapsed = !collapsed),
    );

    return Listener(
      onPointerDown: (_) => _idle.activity(),
      onPointerHover: (_) => _idle.activity(),
      onPointerSignal: (_) => _idle.activity(),
      child: Scaffold(
        backgroundColor: context.op.background,
        drawer: mobile ? Drawer(width: 290, child: sidebar) : null,
        body: Row(
          children: [
            if (!mobile) sidebar,
            Expanded(
              child: Column(
                children: [
                  _TopBar(session: widget.session),
                  Expanded(
                    child: KeyedSubtree(
                      key: ValueKey(widget.location.toString()),
                      child: widget.child,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.session,
    required this.location,
    required this.collapsed,
    required this.onToggle,
  });

  final AdminSession session;
  final String location;
  final bool collapsed;
  final VoidCallback? onToggle;

  bool _active(String path) => path == '/admin'
      ? location == '/admin' || location == '/admin/'
      : location == path || location.startsWith('$path/');

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final l = context.l10n;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: collapsed ? 76 : 256,
      decoration: BoxDecoration(
        color: op.card,
        border: BorderDirectional(end: BorderSide(color: op.border)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(OPSpace.md),
              child: Row(
                mainAxisAlignment: collapsed
                    ? MainAxisAlignment.center
                    : MainAxisAlignment.spaceBetween,
                children: [
                  if (!collapsed)
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const OPLogo(size: 20),
                          Text(
                            l.admPanelTitle,
                            style: context.text.labelSmall!.copyWith(
                              color: op.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (onToggle != null)
                    OPIconButton(
                      icon: collapsed
                          ? Icons.menu_open_rounded
                          : Icons.menu_rounded,
                      tooltip: collapsed ? l.admExpandMenu : l.admCollapseMenu,
                      onPressed: onToggle,
                    ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: OPSpace.sm,
                  vertical: OPSpace.sm,
                ),
                children: [
                  for (final g in adminNav)
                    if (g.items.any((i) => session.canRead(i.area))) ...[
                      if (!collapsed)
                        Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            OPSpace.md,
                            OPSpace.md,
                            0,
                            OPSpace.xs,
                          ),
                          child: Text(
                            upperCaseFor(context, g.label(l)),
                            style: context.text.labelSmall!.copyWith(
                              color: op.muted,
                              letterSpacing: 0.8,
                            ),
                          ),
                        )
                      else
                        const Divider(height: OPSpace.lg),
                      for (final i in g.items)
                        if (session.canRead(i.area))
                          _NavTile(
                            item: i,
                            active: _active(i.path),
                            collapsed: collapsed,
                          ),
                    ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.item,
    required this.active,
    required this.collapsed,
  });

  final AdminNavItem item;
  final bool active;
  final bool collapsed;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final label = item.label(context.l10n);
    final tile = Material(
      color: active ? op.tint : Colors.transparent,
      borderRadius: OPRadius.mediumAll,
      child: InkWell(
        borderRadius: OPRadius.mediumAll,
        onTap: () {
          Scaffold.maybeOf(context)?.closeDrawer();
          context.go(item.path);
        },
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: collapsed ? 0 : OPSpace.md,
            vertical: 10,
          ),
          child: Row(
            mainAxisAlignment: collapsed
                ? MainAxisAlignment.center
                : MainAxisAlignment.start,
            children: [
              Icon(
                item.icon,
                size: OPSize.icon,
                color: active ? op.primary : op.muted,
              ),
              if (!collapsed) ...[
                const SizedBox(width: OPSpace.md),
                Expanded(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyMedium!.copyWith(
                      color: active ? op.primary : op.ink,
                      fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
    return Semantics(
      selected: active,
      button: true,
      label: label,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: collapsed ? Tooltip(message: label, child: tile) : tile,
      ),
    );
  }
}

/// New support messages and sync errors, for the bell.
final adminAlertsProvider = StreamProvider<List<(String, String, String)>>((
  ref,
) {
  final s = ref.watch(adminSessionProvider).value;
  if (s == null) return Stream.value(const []);
  final db = ref.watch(firestoreProvider);
  if (!s.canRead(AdminArea.support)) {
    return db
        .collection('storeStatus')
        .snapshots()
        .map(
          (snap) => [
            for (final d in snap.docs)
              if ((d.data()['lastError'] ?? '') != '')
                ('sync', d.id, '/admin/stores'),
          ],
        );
  }
  return db
      .collection('supportMessages')
      .where('status', isEqualTo: 'new')
      .limit(20)
      .snapshots()
      .map(
        (snap) => [
          for (final d in snap.docs)
            (
              'support',
              '${d.data()['name'] ?? d.data()['email'] ?? ''}',
              '/admin/support/${d.id}',
            ),
        ],
      );
});

class _TopBar extends ConsumerStatefulWidget {
  const _TopBar({required this.session});
  final AdminSession session;

  @override
  ConsumerState<_TopBar> createState() => _TopBarState();
}

class _TopBarState extends ConsumerState<_TopBar> {
  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final l = context.l10n;
    final mobile = context.isMobile;
    final prefs = ref.watch(adminPrefsProvider);
    final language = ref.watch(adminLanguageProvider);
    final alerts = ref.watch(adminAlertsProvider).value ?? const [];
    final s = widget.session;

    return Container(
      height: 64,
      padding: EdgeInsets.symmetric(
        horizontal: mobile ? OPSpace.sm : OPSpace.xl,
      ),
      decoration: BoxDecoration(
        color: op.card,
        border: Border(bottom: BorderSide(color: op.border)),
      ),
      child: Row(
        children: [
          if (mobile)
            OPIconButton(
              icon: OPIcons.menu,
              tooltip: l.admOpenMenu,
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          if (s.canRead(AdminArea.products))
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: OPSearchField(
                    hint: l.admSearchProducts,
                    height: 42,
                    onSubmitted: (q) => context.go(
                      Uri(
                        path: '/admin/products',
                        queryParameters: q.trim().isEmpty
                            ? null
                            : {'q': q.trim()},
                      ).toString(),
                    ),
                  ),
                ),
              ),
            )
          else
            const Spacer(),
          const SizedBox(width: OPSpace.sm),
          PopupMenuButton<AppLanguage>(
            tooltip: l.admLanguage,
            icon: Icon(OPIcons.language, color: op.ink),
            initialValue: language,
            onSelected: ref.read(adminPrefsProvider.notifier).setLanguage,
            itemBuilder: (_) => [
              for (final lang in AppLanguage.values)
                PopupMenuItem(
                  value: lang,
                  child: Text('${lang.nativeName}  ·  ${lang.label}'),
                ),
            ],
          ),
          OPIconButton(
            icon: prefs.theme == ThemeMode.dark
                ? OPIcons.lightMode
                : OPIcons.darkMode,
            tooltip: prefs.theme == ThemeMode.dark
                ? l.admLightMode
                : l.admDarkMode,
            onPressed: () => ref
                .read(adminPrefsProvider.notifier)
                .setTheme(
                  prefs.theme == ThemeMode.dark
                      ? ThemeMode.light
                      : ThemeMode.dark,
                ),
          ),
          PopupMenuButton<String>(
            tooltip: l.admNotifications,
            icon: Badge(
              isLabelVisible: alerts.isNotEmpty,
              label: Text('${alerts.length}'),
              backgroundColor: op.primary,
              child: Icon(OPIcons.bell, color: op.ink),
            ),
            onSelected: (path) => context.go(path),
            itemBuilder: (_) => alerts.isEmpty
                ? [
                    PopupMenuItem(
                      enabled: false,
                      child: Text(l.admNoNotifications),
                    ),
                  ]
                : [
                    for (final (kind, text, path) in alerts)
                      PopupMenuItem(
                        value: path,
                        child: ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(
                            kind == 'support'
                                ? Icons.mail_outline_rounded
                                : Icons.sync_problem_rounded,
                            color: op.primary,
                          ),
                          title: Text(
                            kind == 'support'
                                ? l.admAlertNewMessage
                                : l.admAlertSyncError,
                          ),
                          subtitle: Text(
                            text,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                  ],
          ),
          PopupMenuButton<String>(
            tooltip: l.admProfileMenu,
            offset: const Offset(0, 48),
            onSelected: (v) async {
              switch (v) {
                case 'mfa':
                  context.go('/admin/mfa');
                case 'shop':
                  context.go('/');
                case 'out':
                  await ref.read(adminAuthProvider).signOut();
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                enabled: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.name, style: context.text.titleSmall),
                    Text(s.email, style: context.text.bodySmall),
                    const SizedBox(height: 4),
                    StatusPill(roleLabel(l, s.role!), tone: Tone.info),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              PopupMenuItem(value: 'mfa', child: Text(l.admTwoStep)),
              PopupMenuItem(value: 'shop', child: Text(l.admOpenShop)),
              PopupMenuItem(value: 'out', child: Text(l.admSignOut)),
            ],
            child: Padding(
              padding: const EdgeInsets.all(OPSpace.xs),
              child: CircleAvatar(
                radius: 17,
                backgroundColor: op.tint,
                child: Text(
                  s.name.isEmpty ? '?' : s.name.characters.first.toUpperCase(),
                  style: context.text.labelLarge!.copyWith(color: op.primary),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String roleLabel(AppLocalizations l, AdminRole r) => switch (r) {
  AdminRole.owner => l.admRoleOwner,
  AdminRole.manager => l.admRoleManager,
  AdminRole.editor => l.admRoleEditor,
  AdminRole.support => l.admRoleSupport,
  AdminRole.viewer => l.admRoleViewer,
};
