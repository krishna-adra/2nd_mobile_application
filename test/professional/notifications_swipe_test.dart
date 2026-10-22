import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:second_careers/stylesheet/app_theme.dart';
import 'package:second_careers/app/professional/notifications/notifications_screen.dart';
import 'package:second_careers/models/professional/notification_item.dart';
import 'package:second_careers/services/api/api_exception.dart';
import 'package:second_careers/services/professional/notifications_service.dart';
import 'package:second_careers/store/professional/notifications_store.dart';

const _items = [
  NotificationItem(id: '1', message: 'Your application was viewed', relativeTime: '2 hours ago', isUnread: true),
  NotificationItem(id: '2', message: 'New session starts soon', relativeTime: '3 hours ago', isUnread: false),
];

class _FakeService implements NotificationsService {
  _FakeService({this.fail = false});

  final bool fail;
  final List<String?> deleted = [];

  @override
  String get listPath => '';

  @override
  Future<List<NotificationItem>> fetch() async => _items;

  @override
  Future<void> delete({String? id}) async {
    deleted.add(id);
    if (fail) throw const ApiException('Could not delete the notification');
  }
}

Future<NotificationsStore> _pump(WidgetTester tester, _FakeService service) async {
  final store = NotificationsStore(service);
  await tester.pumpWidget(
    ChangeNotifierProvider.value(value: store, child: MaterialApp(theme: AppTheme.light, home: const NotificationsScreen())),
  );
  await tester.pumpAndSettle();
  return store;
}

void main() {
  testWidgets('shows the swipe hint and Clear all while the list has items', (tester) async {
    await _pump(tester, _FakeService());
    expect(find.text('Swipe left on a notification to dismiss it.'), findsOneWidget);
    expect(find.text('Clear all'), findsOneWidget);
  });

  testWidgets('swiping left removes the row at once and calls delete', (tester) async {
    final service = _FakeService();
    final store = await _pump(tester, service);
    await tester.drag(find.text('Your application was viewed'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(find.text('Your application was viewed'), findsNothing);
    expect(service.deleted, ['1']);
    expect(store.items.length, 1);
  });

  testWidgets('a failed delete restores the notification', (tester) async {
    final store = await _pump(tester, _FakeService(fail: true));
    await tester.drag(find.text('Your application was viewed'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(store.items.length, 2);
    expect(find.text('Your application was viewed'), findsOneWidget);
  });

  testWidgets('the hint is hidden once the list is empty', (tester) async {
    await _pump(tester, _FakeService());
    await tester.tap(find.text('Clear all'));
    await tester.pumpAndSettle();
    expect(find.text('Swipe left on a notification to dismiss it.'), findsNothing);
  });
}
