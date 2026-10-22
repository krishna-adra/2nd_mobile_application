import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:second_careers/models/employer/pool_filters.dart';
import 'package:second_careers/services/api/api_client.dart';
import 'package:second_careers/services/employer/employer_pool_service.dart';
import 'package:second_careers/store/employer/employer_pool_store.dart';

import '../support/memory_token_storage.dart';

const int _kTotal = 25;
const int _kSize = 10;

void main() {
  late List<Map<String, dynamic>> bodies;
  late bool failNext;
  late int idOffset;
  late EmployerPoolStore store;

  setUp(() {
    bodies = [];
    failNext = false;
    idOffset = 0;
    final api = ApiClient(
      tokens: MemoryTokenStorage(),
      client: MockClient((request) async {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        bodies.add(body);
        if (failNext) {
          failNext = false;
          return http.Response(jsonEncode({'error_code': 1, 'message': 'Page failed', 'data': null}), 200);
        }
        final page = body['page_number'] as int;
        final start = (page - 1) * _kSize;
        final count = (_kTotal - start).clamp(0, _kSize);
        final items = [
          for (var i = 0; i < count; i++) {'professional_id': '2C-PR-${start + i + idOffset}'},
        ];
        return http.Response(jsonEncode({'error_code': 0, 'message': 'ok', 'data': {'total_professionals': _kTotal, 'final_result': items}}), 200);
      }),
    );
    store = EmployerPoolStore(EmployerPoolService(api));
  });

  test('pages append in order and stop when the total is reached', () async {
    await store.load();
    expect(store.professionals, hasLength(10));
    expect(store.hasMore, isTrue);
    await store.loadMore();
    await store.loadMore();
    expect(store.professionals, hasLength(_kTotal));
    expect(store.hasMore, isFalse);
    await store.loadMore();
    expect(bodies.map((b) => b['page_number']), [1, 2, 3]);
  });

  test('profiles seen twice are kept once', () async {
    await store.load();
    idOffset = -5;
    await store.loadMore();
    final ids = store.professionals.map((p) => p.professionalId).toList();
    expect(ids.toSet().length, ids.length);
    expect(ids, hasLength(15));
  });

  test('a failed page keeps the list, shows the error and retries the same page', () async {
    await store.load();
    failNext = true;
    await store.loadMore();
    expect(store.loadMoreError, 'Page failed');
    expect(store.professionals, hasLength(10));
    await store.loadMore();
    expect(store.loadMoreError, isNull);
    expect(store.professionals, hasLength(20));
    expect(bodies.map((b) => b['page_number']), [1, 2, 2]);
  });

  test('a filter change resets the list to page 1', () async {
    await store.load();
    await store.loadMore();
    await store.applyFilters(const PoolFilters(genders: ['Female']));
    expect(store.professionals, hasLength(10));
    expect(store.pagesLoaded, 1);
    expect(bodies.last['page_number'], 1);
    expect(bodies.last['gender'], ['Female']);
  });

  test('refresh reloads page 1 and drops the later pages', () async {
    await store.load();
    await store.loadMore();
    await store.refresh();
    expect(store.professionals, hasLength(10));
    expect(store.total, _kTotal);
    expect(store.isLoading, isFalse);
  });
}
