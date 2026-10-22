import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:second_careers/app/employer/shell/employer_shell.dart';
import 'package:second_careers/models/employer/pool_filters.dart';
import 'package:second_careers/services/api/employer_endpoints.dart';
import 'package:second_careers/services/employer/employer_home_service.dart';
import 'package:second_careers/services/employer/employer_pool_service.dart';
import 'package:second_careers/services/employer/employer_profile_service.dart';
import 'package:second_careers/services/professional/chatbot_service.dart';
import 'package:second_careers/services/professional/user_service.dart';
import 'package:second_careers/store/common/user_store.dart';
import 'package:second_careers/store/employer/employer_home_store.dart';
import 'package:second_careers/store/employer/employer_nav_store.dart';
import 'package:second_careers/store/employer/employer_pool_store.dart';
import 'package:second_careers/store/employer/employer_profile_store.dart';
import 'package:second_careers/store/professional/chatbot_store.dart';

import '../support/recording_client.dart';

const List<String> _fontFiles = [
  'Regular',
  'Medium',
  'SemiBold',
  'Bold',
  'ExtraBold',
];
const Duration _settle = Duration(milliseconds: 400);

void main() {
  late RecordingBackend backend;
  late EmployerNavStore nav;
  late EmployerPoolStore pool;

  setUpAll(() async {
    final loader = FontLoader('Manrope');
    for (final weight in _fontFiles) {
      loader.addFont(
        rootBundle.load('assets/fonts/Manrope/Manrope-$weight.ttf'),
      );
    }
    await loader.load();
  });

  Future<void> pumpShell(WidgetTester tester) async {
    backend = RecordingBackend();
    final api = backend.api;
    nav = EmployerNavStore();
    pool = EmployerPoolStore(EmployerPoolService(api));
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => UserStore(UserService(api))),
          ChangeNotifierProvider.value(value: nav),
          ChangeNotifierProvider(
            create: (_) => ChatbotStore(ChatbotService(api)),
          ),
          ChangeNotifierProvider(
            create: (_) => EmployerHomeStore(EmployerHomeService(api)),
          ),
          ChangeNotifierProvider.value(value: pool),
          ChangeNotifierProvider(
            create: (_) => EmployerProfileStore(EmployerProfileService(api)),
          ),
        ],
        child: const MaterialApp(home: EmployerShell()),
      ),
    );
    await tester.pump(_settle);
  }

  Future<void> openTab(WidgetTester tester, String label) async {
    await tester.tap(find.text(label).last);
    await tester.pump(_settle);
    await tester.pump(_settle);
  }

  String fieldText(WidgetTester tester) => tester
      .widgetList<TextField>(find.byType(TextField))
      .map((f) => f.controller?.text ?? '')
      .join();

  testWidgets(
    'first visit loads the pool once; coming back resets search and filters and reloads page 1',
    (tester) async {
      await pumpShell(tester);
      await openTab(tester, 'Pool');
      expect(backend.to(EmployerEndpoints.poolDashboard), hasLength(1));

      await tester.enterText(find.byType(TextField).first, 'analyst');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pump(_settle);
      await pool.applyFilters(const PoolFilters(genders: ['Female']));
      await tester.pump(_settle);
      expect(pool.searchText, 'analyst');
      expect(pool.filters.isEmpty, isFalse);
      expect(backend.to(EmployerEndpoints.poolSearchFilter), isNotEmpty);

      await openTab(tester, 'Home');
      final plainBefore = backend.to(EmployerEndpoints.poolDashboard).length;
      await openTab(tester, 'Pool');

      expect(pool.searchText, isEmpty);
      expect(pool.filters.isEmpty, isTrue);
      expect(fieldText(tester), isEmpty);
      final plain = backend.to(EmployerEndpoints.poolDashboard);
      expect(plain.length, plainBefore + 1);
      expect(plain.last.json['page_number'], 1);
      expect(backend.requests.last.path, EmployerEndpoints.poolDashboard);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('a reply from the previous visit is ignored', (tester) async {
    await pumpShell(tester);
    await openTab(tester, 'Pool');
    final stale = pool.search('old');
    await pool.resetAndLoad();
    await stale;
    expect(pool.searchText, isEmpty);
    expect(pool.hasQuery, isFalse);
  });
}
