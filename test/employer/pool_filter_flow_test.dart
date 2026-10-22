import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:second_careers/app/employer/pool/employer_pool_screen.dart';
import 'package:second_careers/public/app_icons.dart';
import 'package:second_careers/services/api/api_client.dart';
import 'package:second_careers/services/api/employer_endpoints.dart';
import 'package:second_careers/services/employer/employer_pool_service.dart';
import 'package:second_careers/services/professional/user_service.dart';
import 'package:second_careers/store/common/user_store.dart';
import 'package:second_careers/store/employer/employer_nav_store.dart';
import 'package:second_careers/store/employer/employer_pool_store.dart';

import '../support/memory_token_storage.dart';

const List<String> _fontFiles = ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold'];

Map<String, Object?> _page(int total, int count) => {
      'total_professionals': total,
      'final_result': [for (var i = 0; i < count; i++) {'professional_id': '2C-PR-10$i', 'yrs_of_experience': 20, 'location': 'Pune, India'}],
    };

void main() {
  late List<(String, Map<String, dynamic>)> calls;
  late Map<String, Object?> data;

  setUpAll(() async {
    final loader = FontLoader('Manrope');
    for (final weight in _fontFiles) {
      loader.addFont(rootBundle.load('assets/fonts/Manrope/Manrope-$weight.ttf'));
    }
    await loader.load();
  });

  // The bundle caches the load future of the previous test's fake-async zone.
  setUp(rootBundle.clear);

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    calls = [];
    data = {EmployerEndpoints.poolDashboard: _page(25, 10), EmployerEndpoints.poolSearchFilter: _page(1, 1)};
    final api = ApiClient(
      tokens: MemoryTokenStorage(),
      client: MockClient((request) async {
        final body = request.body.isEmpty ? <String, dynamic>{} : jsonDecode(request.body) as Map<String, dynamic>;
        calls.add((request.url.path, body));
        return http.Response(jsonEncode({'error_code': 0, 'message': 'ok', 'data': data[request.url.path] ?? {}}), 200);
      }),
    );
    final user = UserStore(UserService(api));
    await user.load();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: user),
          ChangeNotifierProvider(create: (_) => EmployerNavStore()..select(EmployerTab.pool)),
          ChangeNotifierProvider(create: (_) => EmployerPoolStore(EmployerPoolService(api))),
        ],
        child: const MaterialApp(home: Scaffold(body: EmployerPoolScreen())),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openFilters(WidgetTester tester) async {
    await tester.tap(find.byIcon(AppIcons.filter));
    for (var i = 0; i < 20 && find.text('Apply filter').evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pumpAndSettle();
    }
  }

  Future<void> choose(WidgetTester tester, String row, List<String> options) async {
    final target = find.textContaining(row);
    if (target.evaluate().isEmpty) await tester.dragUntilVisible(target, find.byType(ListView).last, const Offset(0, -150));
    await tester.tap(target.first);
    await tester.pumpAndSettle();
    for (final o in options) {
      await tester.tap(find.text(o).last);
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Done').last);
    await tester.pumpAndSettle();
  }

  Map<String, dynamic> lastSearch() => calls.lastWhere((c) => c.$1 == EmployerEndpoints.poolSearchFilter).$2;

  testWidgets('applying a gender filter posts it to the search endpoint and updates the list', (tester) async {
    await pump(tester);
    await openFilters(tester);
    expect(find.text('Filter'), findsOneWidget);
    await choose(tester, 'Gender', ['Female']);
    await tester.tap(find.text('Apply filter'));
    await tester.pumpAndSettle();
    expect(lastSearch()['gender'], ['Female']);
    expect(lastSearch()['page_number'], 1);
    expect(find.text('Showing 1 of 1 profiles'), findsOneWidget);
    expect(find.bySemanticsLabel('Filters, 1 active'), findsOneWidget);
  });

  testWidgets('every multi filter is sent as its labels', (tester) async {
    await pump(tester);
    await openFilters(tester);
    await choose(tester, 'Country', ['India']);
    await choose(tester, 'Industry', ['Agriculture', 'Automobile']);
    await choose(tester, 'Sectors', ['Startup']);
    await choose(tester, 'Experience', ['25 Yrs +']);
    await choose(tester, 'Functional specialization', ['Consulting, Advisory']);
    await tester.tap(find.text('Apply filter'));
    await tester.pumpAndSettle();
    final body = lastSearch();
    expect(body['country'], ['India']);
    expect(body['industry_sector'], ['Agriculture', 'Automobile']);
    expect(body['sector'], ['Startup']);
    expect(body['experience'], ['25 Yrs +']);
    expect(body['functional_specification'], ['Consulting, Advisory']);
    expect(find.bySemanticsLabel('Filters, 5 active'), findsOneWidget);
  });

  testWidgets('reopening the sheet keeps the chosen values and Clear resets the list', (tester) async {
    await pump(tester);
    await openFilters(tester);
    await choose(tester, 'Gender', ['Male']);
    await tester.tap(find.text('Apply filter'));
    await tester.pumpAndSettle();
    await openFilters(tester);
    expect(find.text('Male'), findsWidgets);
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    expect(calls.last.$1, EmployerEndpoints.poolDashboard);
    expect(calls.last.$2, {'page_number': 1});
  });

  testWidgets('search text and a filter combine, and scrolling to the end keeps both', (tester) async {
    await pump(tester);
    data[EmployerEndpoints.poolSearchFilter] = _page(25, 10);
    await tester.enterText(find.byType(TextField).first, 'CHRO');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(lastSearch()['search_text'], 'CHRO');
    await openFilters(tester);
    await choose(tester, 'Gender', ['Female']);
    await tester.tap(find.text('Apply filter'));
    await tester.pumpAndSettle();
    expect(lastSearch()['search_text'], 'CHRO');
    expect(lastSearch()['gender'], ['Female']);
    expect(lastSearch()['page_number'], 1);
    await tester.drag(find.byType(ListView).last, const Offset(0, -5000));
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    expect(lastSearch()['page_number'], 2);
    expect(lastSearch()['search_text'], 'CHRO');
    expect(lastSearch()['gender'], ['Female']);
  });

  testWidgets('an empty filter result offers Clear all filters', (tester) async {
    await pump(tester);
    data[EmployerEndpoints.poolSearchFilter] = _page(0, 0);
    await openFilters(tester);
    await choose(tester, 'Gender', ['Female']);
    await tester.tap(find.text('Apply filter'));
    await tester.pumpAndSettle();
    expect(find.text('Clear all filters'), findsOneWidget);
    await tester.tap(find.text('Clear all filters'));
    await tester.pumpAndSettle();
    expect(calls.last.$1, EmployerEndpoints.poolDashboard);
    expect(find.text('Clear all filters'), findsNothing);
  });
}
