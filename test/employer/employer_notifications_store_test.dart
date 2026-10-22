import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:second_careers/services/api/api_client.dart';
import 'package:second_careers/services/api/api_endpoints.dart';
import 'package:second_careers/services/api/employer_endpoints.dart';
import 'package:second_careers/services/professional/notifications_service.dart';
import 'package:second_careers/store/employer/employer_notifications_store.dart';

import '../support/memory_token_storage.dart';

const List<Map<String, Object>> _items = [
  {'id': 1, 'msg': 'A candidate applied for Chief Financial Officer.', 'relative_time': '1 hour ago', 'view_status': 'N'},
  {'id': 2, 'msg': 'Your subscription has been renewed.', 'relative_time': '2 days ago', 'view_status': 'Y'},
];

EmployerNotificationsStore _store(List<String> paths, List<int> badge, {bool failDelete = false}) {
  final api = ApiClient(
    tokens: MemoryTokenStorage(),
    client: MockClient((request) async {
      paths.add(request.url.path);
      if (request.url.path.endsWith(ApiEndpoints.deleteNotifications) && failDelete) {
        return http.Response(jsonEncode({'error_code': 1, 'message': 'Could not delete', 'data': null}), 200);
      }
      return http.Response(jsonEncode({'error_code': 0, 'message': 'ok', 'data': _items}), 200);
    }),
  );
  return EmployerNotificationsStore(
    NotificationsService(api, listPath: EmployerEndpoints.notifications),
    onUnreadChanged: badge.add,
  );
}

void main() {
  test('loads the list and reports the unread count for the bell badge', () async {
    final paths = <String>[];
    final badge = <int>[];
    final store = _store(paths, badge);
    await store.load();
    expect(store.items, hasLength(2));
    expect(store.unreadCount, 1);
    expect(badge.last, 1);
    expect(paths.single, endsWith(EmployerEndpoints.notifications));
  });

  test('dismissing removes the item at once and keeps it gone on success', () async {
    final store = _store([], []);
    await store.load();
    final error = await store.delete(store.items.first);
    expect(error, isNull);
    expect(store.items.map((n) => n.id), ['2']);
  });

  test('a refused dismiss restores the list and the badge', () async {
    final badge = <int>[];
    final store = _store([], badge, failDelete: true);
    await store.load();
    final error = await store.delete(store.items.first);
    expect(error, 'Could not delete');
    expect(store.items, hasLength(2));
    expect(badge.last, 1);
  });

  test('clear all empties the list', () async {
    final store = _store([], []);
    await store.load();
    await store.deleteAll();
    expect(store.items, isEmpty);
  });
}
