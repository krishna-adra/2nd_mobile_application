import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:second_careers/services/api/api_client.dart';
import 'package:second_careers/services/employer/employer_pool_service.dart';

import '../support/memory_token_storage.dart';

void main() {
  test('backend 404 "No professionals found!" is an empty page, not an error', () async {
    final api = ApiClient(
      tokens: MemoryTokenStorage(),
      client: MockClient((_) async => http.Response(
            jsonEncode({'error_code': 404, 'message': 'No professionals found!', 'success': false, 'data': {'final_result': [], 'total_professionals': 0}}),
            200,
            headers: {'content-type': 'application/json'},
          )),
    );
    final page = await EmployerPoolService(api).search({'search_text': '', 'gender': ['Male'], 'page_number': 1});
    expect(page.professionals, isEmpty);
    expect(page.total, 0);
  });

  test('backend "No records found" with empty data is an empty page', () async {
    final api = ApiClient(
      tokens: MemoryTokenStorage(),
      client: MockClient((_) async => http.Response(
            jsonEncode({'error_code': 0, 'message': 'No records found', 'success': true, 'data': {}}),
            200,
            headers: {'content-type': 'application/json'},
          )),
    );
    final page = await EmployerPoolService(api).search({'search_text': 'x', 'page_number': 1});
    expect(page.professionals, isEmpty);
  });
}
