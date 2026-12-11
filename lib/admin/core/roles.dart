/// Admin roles and what each one may see and change.
///
/// The same table is enforced on the server by firestore.rules,
/// storage.rules and the Cloud Functions in functions/src/admin/roles.ts.
/// This copy only decides what the panel shows: hiding a button is a
/// courtesy, the rules are the lock.
library;

/// A role is stored as the `role` custom claim on the admin's account.
enum AdminRole {
  /// Everything, including the admin team and settings.
  owner,

  /// Everything except the admin team and settings.
  manager,

  /// Products, catalogue, content, marketing and translations.
  editor,

  /// Support inbox; users read-only.
  support,

  /// Reads the dashboard, catalogue, content and reports; changes nothing.
  viewer;

  static AdminRole? parse(Object? claim) =>
      AdminRole.values.where((r) => r.name == claim).firstOrNull;

  /// Owners and managers must sign in with a second step (MFA).
  bool get needsMfa => this == owner || this == manager;
}

/// The parts of the panel, one per sidebar entry group.
enum AdminArea {
  dashboard,
  products,
  catalog,
  content,
  marketing,
  newsletter,
  stores,
  earnings,
  users,
  support,
  translations,
  reports,
  team,
  settings,
  audit,
  security,
}

const _read = <AdminArea, Set<AdminRole>>{
  AdminArea.dashboard: {..._all},
  AdminArea.products: {..._all},
  AdminArea.catalog: {..._all},
  AdminArea.content: {..._all},
  AdminArea.marketing: {
    AdminRole.owner,
    AdminRole.manager,
    AdminRole.editor,
    AdminRole.viewer,
  },
  AdminArea.newsletter: {AdminRole.owner, AdminRole.manager},
  AdminArea.stores: {..._all},
  AdminArea.earnings: {AdminRole.owner, AdminRole.manager, AdminRole.viewer},
  AdminArea.users: {AdminRole.owner, AdminRole.manager, AdminRole.support},
  AdminArea.support: {AdminRole.owner, AdminRole.manager, AdminRole.support},
  AdminArea.translations: {..._all},
  AdminArea.reports: {AdminRole.owner, AdminRole.manager, AdminRole.viewer},
  AdminArea.team: {AdminRole.owner},
  AdminArea.settings: {AdminRole.owner},
  AdminArea.audit: {AdminRole.owner, AdminRole.manager},
  AdminArea.security: {AdminRole.owner, AdminRole.manager, AdminRole.support},
};

const _write = <AdminArea, Set<AdminRole>>{
  AdminArea.products: _editors,
  AdminArea.catalog: _editors,
  AdminArea.content: _editors,
  AdminArea.marketing: _editors,
  AdminArea.newsletter: {AdminRole.owner, AdminRole.manager},
  AdminArea.stores: {AdminRole.owner, AdminRole.manager},
  AdminArea.earnings: {AdminRole.owner, AdminRole.manager},
  AdminArea.users: {AdminRole.owner, AdminRole.manager},
  AdminArea.support: {AdminRole.owner, AdminRole.manager, AdminRole.support},
  AdminArea.translations: _editors,
  AdminArea.team: {AdminRole.owner},
  AdminArea.settings: {AdminRole.owner},
};

const _all = {
  AdminRole.owner,
  AdminRole.manager,
  AdminRole.editor,
  AdminRole.support,
  AdminRole.viewer,
};
const _editors = {AdminRole.owner, AdminRole.manager, AdminRole.editor};

extension AdminRolePermissions on AdminRole {
  bool canRead(AdminArea area) => _read[area]?.contains(this) ?? false;
  bool canWrite(AdminArea area) => _write[area]?.contains(this) ?? false;
}
