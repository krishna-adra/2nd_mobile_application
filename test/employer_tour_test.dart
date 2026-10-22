import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:second_careers/components/employer/tour/employer_home_tour.dart';
import 'package:second_careers/components/professional/tour/tour_gate.dart';
import 'package:second_careers/components/professional/tour/tour_keys.dart';
import 'package:second_careers/components/professional/tour/tour_tab_visibility.dart';
import 'package:second_careers/json/employer/employer_tour_json.dart';
import 'package:second_careers/json/professional/tour_json.dart';
import 'package:second_careers/models/common/user_role.dart';
import 'package:second_careers/models/employer/home_dashboard.dart';
import 'package:second_careers/models/employer/home_job_status.dart';
import 'package:second_careers/services/api/api_client.dart';
import 'package:second_careers/services/employer/employer_home_service.dart';
import 'package:second_careers/store/employer/employer_home_store.dart';
import 'package:second_careers/store/employer/employer_nav_store.dart';
import 'package:second_careers/store/professional/tour_store.dart';

import 'support/memory_flag_storage.dart';
import 'support/memory_token_storage.dart';

class _FakeHomeService extends EmployerHomeService {
  _FakeHomeService(super.api, {required this.isFirstVisit});

  final bool isFirstVisit;

  @override
  Future<HomeDashboard> fetchDashboard(HomeJobStatus status) async =>
      HomeDashboard(isFirstVisit: isFirstVisit);
}

class _Data extends ChangeNotifier {}

ApiClient _api() => ApiClient(
  tokens: MemoryTokenStorage(),
  client: MockClient((_) async => http.Response('{}', 200)),
);

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 250));
  }
}

Widget _targets(Widget tour) => Stack(
  children: [
    Column(
      children: [
        SizedBox(key: TourKeys.accountMenu, width: 40, height: 40),
        SizedBox(key: TourKeys.postJob, width: 120, height: 40),
        const Spacer(),
        Row(
          children: [
            SizedBox(key: TourKeys.navApplicants, width: 60, height: 40),
            SizedBox(key: TourKeys.navPool, width: 60, height: 40),
          ],
        ),
      ],
    ),
    tour,
  ],
);

void main() {
  late MemoryFlagStorage flags;
  late TourStore tour;
  late EmployerHomeStore home;
  late EmployerTourJson json;
  final account = tourAccountId(
    email: 'boss@example.com',
    role: UserRole.employer,
  );

  setUpAll(() async => json = await EmployerTourJson.load());

  Future<void> pumpHome(
    WidgetTester tester, {
    required bool isFirstVisit,
  }) async {
    flags = MemoryFlagStorage();
    tour = TourStore(flags);
    await tour.bindAccount(account);
    home = EmployerHomeStore(
      _FakeHomeService(_api(), isFirstVisit: isFirstVisit),
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: tour),
          ChangeNotifierProvider.value(value: home),
          ChangeNotifierProvider(create: (_) => EmployerNavStore()),
          Provider.value(value: json),
        ],
        child: MaterialApp(
          home: Scaffold(body: _targets(const EmployerHomeTour())),
        ),
      ),
    );
    await home.refresh();
    await _settle(tester);
  }

  testWidgets(
    'first visit starts the employer home tour, Finish clears it for good',
    (tester) async {
      await pumpHome(tester, isFirstVisit: true);
      expect(tour.showHome, isTrue);
      expect(tour.showPool, isTrue);
      expect(find.text('Welcome to 2nd Careers!'), findsOneWidget);
      expect(find.text('1/5'), findsOneWidget);

      for (var i = 0; i < 4; i++) {
        await tester.tap(find.text('Next'));
        await _settle(tester);
      }
      expect(
        find.text(
          'Explore professionals on the 2nd Careers platform seeking opportunities.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Finish'));
      await _settle(tester);

      expect(tour.showHome, isFalse);
      expect(
        tour.showPool,
        isTrue,
        reason: 'the pool tour waits for the Pool tab',
      );
      await home.refresh();
      await _settle(tester);
      expect(
        tour.showHome,
        isFalse,
        reason: 'a second 200 must not restart it',
      );
      expect(find.text('Welcome to 2nd Careers!'), findsNothing);
    },
  );

  testWidgets('Skip also clears the flag', (tester) async {
    await pumpHome(tester, isFirstVisit: true);
    await tester.tap(find.text('Skip'));
    await _settle(tester);
    expect(tour.showHome, isFalse);
  });

  testWidgets('no first visit, no tour', (tester) async {
    await pumpHome(tester, isFirstVisit: false);
    expect(tour.showHome, isFalse);
    expect(find.text('Welcome to 2nd Careers!'), findsNothing);
  });

  group('TourGate ordering', () {
    const steps = [
      TourStep(order: 1, target: 'body', title: 'Welcome', content: 'First'),
    ];

    Future<void> pumpGate(
      WidgetTester tester, {
      required bool isBlocked,
      required TourStore store,
      required GlobalKey<NavigatorState> navigator,
    }) => tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: store),
          ChangeNotifierProvider(create: (_) => _Data()),
          ChangeNotifierProvider(create: (_) => EmployerNavStore()),
        ],
        child: MaterialApp(
          navigatorKey: navigator,
          home: Scaffold(
            body: TourGate<_Data>(
              flag: kShowHomeTourKey,
              isShowing: employerTabShowing(EmployerTab.home),
              isBlocked: isBlocked,
              hasData: (_) => true,
              steps: steps,
              onFinish: () {},
            ),
          ),
        ),
      ),
    );

    testWidgets('waits for a blocker (profile overlay), then starts', (
      tester,
    ) async {
      final store = TourStore(MemoryFlagStorage());
      await store.markFirstVisit();
      final navigator = GlobalKey<NavigatorState>();
      await pumpGate(
        tester,
        isBlocked: true,
        store: store,
        navigator: navigator,
      );
      await _settle(tester);
      expect(find.text('Welcome'), findsNothing);
      await pumpGate(
        tester,
        isBlocked: false,
        store: store,
        navigator: navigator,
      );
      await _settle(tester);
      expect(find.text('Welcome'), findsOneWidget);
    });

    testWidgets('steps aside while a dialog covers the screen and comes back', (
      tester,
    ) async {
      final store = TourStore(MemoryFlagStorage());
      await store.markFirstVisit();
      final navigator = GlobalKey<NavigatorState>();
      await pumpGate(
        tester,
        isBlocked: false,
        store: store,
        navigator: navigator,
      );
      await _settle(tester);
      expect(find.text('Welcome'), findsOneWidget);

      unawaited(
        showDialog<void>(
          context: navigator.currentContext!,
          builder: (_) => const AlertDialog(title: Text('Permission')),
        ),
      );
      await _settle(tester);
      expect(find.text('Welcome'), findsNothing);
      expect(store.showHome, isTrue, reason: 'covering is not finishing');

      navigator.currentState!.pop();
      await _settle(tester);
      expect(find.text('Welcome'), findsOneWidget);
    });
  });
}
