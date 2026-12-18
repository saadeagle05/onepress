import 'package:flutter_test/flutter_test.dart';
import 'package:onepress/admin/core/admin_session.dart';
import 'package:onepress/data/local_store.dart';

void main() {
  test('after an idle sign-out, the next sign-in is not signed straight out',
      () {
    final store = MemoryStore();
    // Last activity an hour ago: the guard sees the admin was away too long.
    store.write(
      'admin.lastActivity',
      DateTime.now()
          .subtract(const Duration(hours: 1))
          .millisecondsSinceEpoch,
    );
    final guard = AdminIdleGuard(store, () {});
    expect(guard.expiredSinceLastVisit, isTrue);

    // The timeout signs out and clears the stored time…
    guard.clear();

    // …so signing in again starts fresh.
    expect(AdminIdleGuard(store, () {}).expiredSinceLastVisit, isFalse);
  });
}
