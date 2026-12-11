import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/l10n.dart';
import '../../../ui/components/components.dart';
import '../../core/admin_data.dart';
import '../../core/admin_session.dart';
import '../../core/format.dart';
import '../../core/labels.dart';
import '../../core/roles.dart';
import '../../ui/admin_shell.dart';
import '../../ui/table.dart';
import '../../ui/widgets.dart';

/// One shopper account, as `adminListUsers` returns it.
class ShopUser {
  ShopUser(this.m);
  final Map<String, dynamic> m;
  String get uid => '${m['uid']}';
  String get name => '${m['name'] ?? ''}';
  String get email => '${m['email'] ?? ''}';
  DateTime? get createdAt => asDate(m['createdAt']);
  DateTime? get lastLogin => asDate(m['lastLogin']);
  bool get disabled => m['disabled'] == true;
  bool get newsletter => m['newsletter'] == true;
  String get country => '${m['country'] ?? ''}';
  String get language => '${m['language'] ?? ''}';
  num get saved => (m['savedItems'] as num?) ?? 0;
  AdminRole? get admin => AdminRole.parse(m['admin'] as String?);
  List<String> get providers =>
      ((m['providers'] as List?) ?? const []).map((p) => '$p').toList();
}

/// All accounts, loaded 1000 at a time through the `adminListUsers` function
/// (accounts live in Firebase Auth, not in Firestore).
class UsersNotifier extends AsyncNotifier<(List<ShopUser>, String?)> {
  @override
  Future<(List<ShopUser>, String?)> build() => _page(null, const []);

  Future<(List<ShopUser>, String?)> _page(
    String? token,
    List<ShopUser> before,
  ) async {
    final res = await callFunction(
      ref.read(functionsProvider),
      'adminListUsers',
      {'limit': 1000, 'pageToken': ?token},
    );
    final users = [
      for (final u in (res['users'] as List? ?? const []))
        ShopUser(Map<String, dynamic>.from(u as Map)),
    ];
    return ([...before, ...users], res['nextPageToken'] as String?);
  }

  Future<void> more() async {
    final (users, token) = state.requireValue;
    if (token == null) return;
    state = AsyncData(await _page(token, users));
  }
}

final usersProvider =
    AsyncNotifierProvider.autoDispose<UsersNotifier, (List<ShopUser>, String?)>(
      UsersNotifier.new,
    );

String providerLabel(String p) => switch (p) {
  'password' => 'Email',
  'google.com' => 'Google',
  'apple.com' => 'Apple',
  _ => p,
};

class UsersPage extends ConsumerStatefulWidget {
  const UsersPage({super.key});

  @override
  ConsumerState<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends ConsumerState<UsersPage> {
  String? _status;
  bool? _newsletter;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = AdminFormat.of(context);
    final users = ref.watch(usersProvider);
    return AdminPage(
      title: l.admNavUsers,
      subtitle: l.admUsersSubtitle,
      actions: [
        OPButton(
          label: l.admRefresh,
          icon: Icons.refresh_rounded,
          compact: true,
          variant: OPButtonVariant.secondary,
          onPressed: () => ref.invalidate(usersProvider),
        ),
      ],
      child: AsyncBody(
        value: users,
        onRetry: () => ref.invalidate(usersProvider),
        builder: (data) {
          final (all, token) = data;
          final rows = all.where((u) {
            if (_status == 'active' && u.disabled) return false;
            if (_status == 'disabled' && !u.disabled) return false;
            if (_status == 'admins' && u.admin == null) return false;
            if (_newsletter != null && u.newsletter != _newsletter) {
              return false;
            }
            return true;
          }).toList();
          final weekAgo = DateTime.now().subtract(const Duration(days: 7));
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StatGrid(
                children: [
                  StatTile(
                    label: l.admUsersTotal,
                    value: f.number(all.length),
                    icon: Icons.people_outline_rounded,
                  ),
                  StatTile(
                    label: l.admNewInSevenDays,
                    value: f.number(
                      all
                          .where(
                            (u) => (u.createdAt ?? DateTime(2000)).isAfter(
                              weekAgo,
                            ),
                          )
                          .length,
                    ),
                    icon: Icons.person_add_alt_rounded,
                  ),
                  StatTile(
                    label: l.admActiveThisWeek,
                    value: f.number(
                      all
                          .where(
                            (u) => (u.lastLogin ?? DateTime(2000)).isAfter(
                              weekAgo,
                            ),
                          )
                          .length,
                    ),
                    icon: Icons.bolt_rounded,
                  ),
                  StatTile(
                    label: l.admSubscribers,
                    value: f.number(all.where((u) => u.newsletter).length),
                    icon: Icons.mark_email_read_outlined,
                  ),
                ],
              ),
              gapSection,
              AdminTable<ShopUser>(
                rows: rows,
                rowKey: (u) => u.uid,
                searchText: (u) => '${u.name} ${u.email} ${u.uid}',
                exportName: 'onepress-users',
                initialSort: 'joined',
                initialDescending: true,
                emptyTitle: l.admNoUsers,
                emptyMessage: l.admNoUsersHelp,
                onTap: (u) =>
                    context.go('/admin/users/${Uri.encodeComponent(u.uid)}'),
                filters: [
                  FilterDropdown<String>(
                    label: l.admStatus,
                    value: _status,
                    options: [
                      ('active', l.admActive),
                      ('disabled', l.admDisabled),
                      ('admins', l.admTeamMembers),
                    ],
                    onChanged: (v) => setState(() => _status = v),
                  ),
                  FilterDropdown<bool>(
                    label: l.admNavNewsletter,
                    value: _newsletter,
                    options: [
                      (true, l.admSubscribed),
                      (false, l.admNotSubscribed),
                    ],
                    onChanged: (v) => setState(() => _newsletter = v),
                  ),
                ],
                columns: [
                  AdminColumn(
                    id: 'name',
                    label: l.admName,
                    flex: 2,
                    sort: (u) => u.name.toLowerCase(),
                    cell: (u) => Text(
                      u.name.isEmpty ? '—' : u.name,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  AdminColumn(
                    id: 'email',
                    label: l.admEmail,
                    flex: 3,
                    sort: (u) => u.email,
                    cell: (u) => Text(
                      u.email,
                      textDirection: TextDirection.ltr,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  AdminColumn(
                    id: 'joined',
                    label: l.admJoined,
                    sort: (u) => u.createdAt?.millisecondsSinceEpoch ?? 0,
                    csv: (u) => u.createdAt?.toIso8601String(),
                    cell: (u) =>
                        Text(u.createdAt == null ? '—' : f.date(u.createdAt!)),
                  ),
                  AdminColumn(
                    id: 'last',
                    label: l.admLastSignIn,
                    sort: (u) => u.lastLogin?.millisecondsSinceEpoch ?? 0,
                    csv: (u) => u.lastLogin?.toIso8601String(),
                    cell: (u) =>
                        Text(u.lastLogin == null ? '—' : f.date(u.lastLogin!)),
                  ),
                  AdminColumn(
                    id: 'country',
                    label: l.admCountry,
                    visible: false,
                    sort: (u) => u.country,
                    cell: (u) => Text(
                      u.country.isEmpty ? '—' : countryLabel(l, u.country),
                    ),
                  ),
                  AdminColumn(
                    id: 'lang',
                    label: l.admLanguage,
                    visible: false,
                    sort: (u) => u.language,
                    cell: (u) => Text(u.language.toUpperCase()),
                  ),
                  AdminColumn(
                    id: 'saved',
                    label: l.admSavedItems,
                    numeric: true,
                    visible: false,
                    sort: (u) => u.saved,
                    cell: (u) => Text(f.number(u.saved)),
                  ),
                  AdminColumn(
                    id: 'via',
                    label: l.admSignInMethod,
                    visible: false,
                    csv: (u) => u.providers.join(' '),
                    cell: (u) =>
                        Text(u.providers.map(providerLabel).join(', ')),
                  ),
                  AdminColumn(
                    id: 'news',
                    label: l.admNavNewsletter,
                    sort: (u) => u.newsletter ? 1 : 0,
                    csv: (u) => u.newsletter,
                    cell: (u) => u.newsletter
                        ? StatusPill(l.admYes, tone: Tone.good)
                        : const Text('—'),
                  ),
                  AdminColumn(
                    id: 'status',
                    label: l.admStatus,
                    sort: (u) => u.disabled ? 1 : 0,
                    csv: (u) =>
                        u.disabled ? 'disabled' : (u.admin?.name ?? 'active'),
                    cell: (u) => u.disabled
                        ? StatusPill(l.admDisabled, tone: Tone.bad)
                        : u.admin != null
                        ? StatusPill(roleLabel(l, u.admin!), tone: Tone.info)
                        : StatusPill(l.admActive, tone: Tone.good),
                  ),
                ],
              ),
              if (token != null) ...[
                gapField,
                Center(
                  child: OPButton(
                    label: l.admLoadMore,
                    compact: true,
                    variant: OPButtonVariant.secondary,
                    onPressed: () => ref.read(usersProvider.notifier).more(),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
