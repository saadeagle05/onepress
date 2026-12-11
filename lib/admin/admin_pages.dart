import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import 'core/admin_session.dart';
import 'core/roles.dart';
import 'pages/catalog/brands_page.dart';
import 'pages/catalog/categories_page.dart';
import 'pages/catalog/collections_page.dart';
import 'pages/content/campaigns_page.dart';
import 'pages/content/coupons_page.dart';
import 'pages/content/home_editor_page.dart';
import 'pages/content/newsletter_page.dart';
import 'pages/content/notifications_page.dart';
import 'pages/content/seo_page.dart';
import 'pages/content/static_pages_page.dart';
import 'pages/dashboard_page.dart';
import 'pages/mfa_page.dart';
import 'pages/people/logins_page.dart';
import 'pages/people/team_page.dart';
import 'pages/people/user_detail_page.dart';
import 'pages/people/users_page.dart';
import 'pages/products/duplicates_page.dart';
import 'pages/products/link_checker_page.dart';
import 'pages/products/product_editor_page.dart';
import 'pages/products/product_import_page.dart';
import 'pages/products/products_page.dart';
import 'pages/reports/reports_page.dart';
import 'pages/settings/audit_page.dart';
import 'pages/settings/settings_page.dart';
import 'pages/stores/earnings_page.dart';
import 'pages/support/support_page.dart';
import 'pages/translations/translations_page.dart';
import 'pages/stores/stores_page.dart';
import 'pages/stores/sync_logs_page.dart';
import 'ui/widgets.dart';

/// The page for an /admin address, or "no access" / "not found".
/// Every page also checks its own permissions; the rules are the real lock.
Widget adminPageFor(Uri uri, AdminSession s) {
  final seg = uri.pathSegments.skip(1).toList(); // after "admin"
  final first = seg.isEmpty ? '' : seg.first;
  final second = seg.length > 1 ? seg[1] : null;

  Widget guard(AdminArea area, Widget Function() page) =>
      s.canRead(area) ? page() : const _NoAccess();

  return switch (first) {
    'mfa' => const MfaSetupPage(inShell: true),
    _ => _builders(first, second, uri, guard),
  };
}

/// Filled in as the pages are added (see the parts list in the README).
Widget _builders(
  String first,
  String? second,
  Uri uri,
  Widget Function(AdminArea, Widget Function()) guard,
) => switch (first) {
  '' => guard(AdminArea.dashboard, () => const DashboardPage()),
  'products' => guard(
    AdminArea.products,
    () => switch (second) {
      null => ProductsPage(query: uri.queryParameters),
      'new' => const ProductEditorPage(),
      'import' => const ProductImportPage(),
      'duplicates' => const DuplicatesPage(),
      'links' => const LinkCheckerPage(),
      final id => ProductEditorPage(productId: Uri.decodeComponent(id)),
    },
  ),
  'categories' => guard(AdminArea.catalog, () => const CategoriesPage()),
  'collections' => guard(AdminArea.catalog, () => const CollectionsPage()),
  'brands' => guard(AdminArea.catalog, () => const BrandsPage()),
  'home' => guard(AdminArea.content, () => const HomeEditorPage()),
  'pages' => guard(AdminArea.content, () => const StaticPagesPage()),
  'seo' => guard(AdminArea.content, () => const SeoPage()),
  'coupons' => guard(AdminArea.marketing, () => const CouponsPage()),
  'campaigns' => guard(AdminArea.marketing, () => const CampaignsPage()),
  'newsletter' => guard(AdminArea.newsletter, () => const NewsletterPage()),
  'notifications' => guard(
    AdminArea.marketing,
    () => const NotificationsPage(),
  ),
  'stores' => guard(AdminArea.stores, () => const StoresPage()),
  'earnings' => guard(AdminArea.earnings, () => const EarningsPage()),
  'sync' => guard(AdminArea.stores, () => const SyncLogsPage()),
  'users' => guard(
    AdminArea.users,
    () => second == null
        ? const UsersPage()
        : UserDetailPage(uid: Uri.decodeComponent(second)),
  ),
  'logins' => guard(AdminArea.security, () => const LoginsPage()),
  'team' => guard(AdminArea.team, () => const TeamPage()),
  'support' => guard(
    AdminArea.support,
    () => SupportPage(
      openId: second == null ? null : Uri.decodeComponent(second),
    ),
  ),
  'translations' => guard(
    AdminArea.translations,
    () => const TranslationsPage(),
  ),
  'settings' => guard(AdminArea.settings, () => const SettingsPage()),
  'audit' => guard(AdminArea.audit, () => const AuditPage()),
  'reports' => guard(AdminArea.reports, () => const ReportsPage()),
  _ => const _NotFound(),
};

class _NoAccess extends StatelessWidget {
  const _NoAccess();

  @override
  Widget build(BuildContext context) => EmptyBox(
    icon: Icons.lock_outline_rounded,
    title: context.l10n.admErrorDeniedTitle,
    message: context.l10n.admErrorDeniedMessage,
  );
}

class _NotFound extends StatelessWidget {
  const _NotFound();

  @override
  Widget build(BuildContext context) => EmptyBox(
    icon: Icons.explore_off_outlined,
    title: context.l10n.admNotFoundTitle,
    message: context.l10n.admNotFoundMessage,
  );
}
