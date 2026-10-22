import 'package:flutter_test/flutter_test.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:second_careers/services/common/notification_permission_service.dart';
import 'package:second_careers/store/professional/notification_permission_store.dart';

import 'support/memory_flag_storage.dart';

class _FakeService implements NotificationPermissionService {
  _FakeService(this.current);

  NotificationAccess current;
  int requests = 0;

  @override
  Future<NotificationAccess> status() async => current;

  @override
  Future<NotificationAccess> request() async {
    requests++;
    return current = NotificationAccess.granted;
  }

  @override
  Future<bool> openSettings() async => true;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('maps OS statuses', () {
    expect(NotificationPermissionService.accessFor(PermissionStatus.granted), NotificationAccess.granted);
    expect(NotificationPermissionService.accessFor(PermissionStatus.denied), NotificationAccess.denied);
    expect(NotificationPermissionService.accessFor(PermissionStatus.permanentlyDenied), NotificationAccess.permanentlyDenied);
  });

  test('prompts once: before it was shown yes, afterwards never', () async {
    final flags = MemoryFlagStorage();
    final store = NotificationPermissionStore(_FakeService(NotificationAccess.denied), flags);
    expect(await store.shouldPrompt(), isTrue);
    await store.markPrompted();
    expect(await store.shouldPrompt(), isFalse);
    expect(flags.values[kNotificationsPromptedKey], isTrue);
  });

  test('does not prompt when the permission is already granted', () async {
    final store = NotificationPermissionStore(_FakeService(NotificationAccess.granted), MemoryFlagStorage());
    expect(await store.shouldPrompt(), isFalse);
    expect(store.isGranted, isTrue);
  });

  test('request updates the state', () async {
    final service = _FakeService(NotificationAccess.denied);
    final store = NotificationPermissionStore(service, MemoryFlagStorage());
    expect(await store.request(), NotificationAccess.granted);
    expect(store.isGranted, isTrue);
    expect(service.requests, 1);
  });
}
