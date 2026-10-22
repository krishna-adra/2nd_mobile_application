import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:second_careers/app/employer/employer_routes.dart';
import 'package:second_careers/app/employer/pricing/employer_checkout_screen.dart';
import 'package:second_careers/app/employer/pricing/employer_pricing_screen.dart';
import 'package:second_careers/components/employer/pricing/employer_cancel_button.dart';
import 'package:second_careers/components/professional/pricing/plan_action_bar.dart';
import 'package:second_careers/components/professional/pricing/plan_tab_selector.dart';
import 'package:second_careers/json/employer/employer_pricing_json.dart';
import 'package:second_careers/models/employer/employer_cancel_action.dart';
import 'package:second_careers/models/employer/employer_plan_action.dart';
import 'package:second_careers/models/employer/employer_plan_status.dart';
import 'package:second_careers/services/api/api_client.dart';
import 'package:second_careers/services/api/employer_endpoints.dart';
import 'package:second_careers/services/employer/employer_pricing_service.dart';
import 'package:second_careers/services/professional/user_service.dart';
import 'package:second_careers/store/common/user_store.dart';
import 'package:second_careers/store/employer/employer_checkout_store.dart';
import 'package:second_careers/store/employer/employer_pricing_store.dart';

import 'support/memory_token_storage.dart';

const List<String> _fontFiles = ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold'];
const List<String> _titles = ['Express', 'Premium', 'Platinum'];
const Size _phone = Size(390, 1800);
const String _okBody = '{"error_code":200,"message":"ok","data":{}}';

Map<String, dynamic> _readJson(String path) => jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

List<Map<String, dynamic>> _cases() =>
    (_readJson('assets/mock/employer/pricing_plan_matrix.json')['cases'] as List).cast<Map<String, dynamic>>();

Map<String, dynamic> _caseStatus(String name) => _cases().firstWhere((c) => c['name'] == name)['status'] as Map<String, dynamic>;

String _statusBody(Map<String, dynamic> status) => jsonEncode({'error_code': 200, 'message': 'ok', 'data': status});

EmployerCancelState _stateOf(String name) => switch (name) {
  'available' => EmployerCancelState.available,
  'cancelled' => EmployerCancelState.cancelled,
  'one_time' => EmployerCancelState.oneTime,
  _ => EmployerCancelState.hidden,
};

void main() {
  late String statusBody;
  late List<http.Request> requests;
  late Completer<void>? cancelGate;
  late String cancelBody;
  late ApiClient api;

  setUpAll(() async {
    final loader = FontLoader('Manrope');
    for (final weight in _fontFiles) {
      loader.addFont(rootBundle.load('assets/fonts/Manrope/Manrope-$weight.ttf'));
    }
    await loader.load();
  });

  setUp(() {
    requests = [];
    cancelGate = null;
    cancelBody = _okBody;
    statusBody = _statusBody(_cases().first['status'] as Map<String, dynamic>);
    api = ApiClient(
      tokens: MemoryTokenStorage(),
      client: MockClient((request) async {
        requests.add(request);
        if (request.url.path == EmployerEndpoints.cancelSubscription) await cancelGate?.future;
        final body = switch (request.url.path) {
          EmployerEndpoints.checkoutStatus => statusBody,
          EmployerEndpoints.cancelSubscription => cancelBody,
          _ => _okBody,
        };
        return http.Response(body, 200, headers: {'content-type': 'application/json'});
      }),
    );
  });

  Future<List<String>> pumpScreen(WidgetTester tester, Widget screen) async {
    final routes = <String>[];
    tester.view
      ..physicalSize = _phone
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final service = EmployerPricingService(api);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<EmployerPricingJson?>.value(value: EmployerPricingJson.fromJson(_readJson('assets/json/employer/pricing.json'))),
          ChangeNotifierProvider(create: (_) => UserStore(UserService(api))),
          ChangeNotifierProvider(create: (_) => EmployerPricingStore(service)),
          ChangeNotifierProvider(create: (_) => EmployerCheckoutStore(service)),
        ],
        child: MaterialApp(
          home: screen,
          onGenerateRoute: (settings) {
            routes.add(settings.name ?? '');
            return MaterialPageRoute<void>(builder: (_) => Scaffold(body: Text('route ${settings.name}')), settings: settings);
          },
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    return routes;
  }

  Future<void> selectTab(WidgetTester tester, String title) async {
    await tester.tap(find.descendant(of: find.byType(PlanTabSelector), matching: find.text(title)));
    await tester.pump();
  }

  PlanActionBar bar(WidgetTester tester) => tester.widget<PlanActionBar>(find.byType(PlanActionBar));

  group('rule matrix (model)', () {
    for (final item in _cases()) {
      test(item['name'] as String, () {
        final status = EmployerPlanStatus.fromJson(item['status'] as Map<String, dynamic>);
        final expected = item['expect'] as Map<String, dynamic>;
        for (final title in _titles) {
          final want = expected[title] as Map<String, dynamic>;
          final action = EmployerPlanAction.forPlan(status: status, planTitle: title, planTitles: _titles, currentPlan: status.displayPlan);
          final cancel = EmployerCancelAction.forPlan(status: status, planTitle: title, currentPlan: status.displayPlan);
          expect(action.label, want['label'], reason: '$title label');
          expect(action.isEnabled, want['enabled'], reason: '$title enabled');
          expect(action.isCurrent, want['current'], reason: '$title current');
          expect(
            isEmployerUpgrade(status: status, planTitle: title, planTitles: _titles, currentPlan: status.displayPlan) && action.isEnabled,
            want['upgrade'],
            reason: '$title upgrade',
          );
          expect(cancel.state, _stateOf(want['cancel'] as String), reason: '$title cancel');
          expect(cancel.isEnabled, want['cancel'] == 'available', reason: '$title cancel enabled');
        }
      });
    }
  });

  group('rule matrix (screen)', () {
    for (final item in _cases()) {
      testWidgets(item['name'] as String, (tester) async {
        statusBody = _statusBody(item['status'] as Map<String, dynamic>);
        await pumpScreen(tester, const EmployerPricingScreen());
        final expectations = item['expect'] as Map<String, dynamic>;
        for (final title in _titles) {
          final want = expectations[title] as Map<String, dynamic>;
          await selectTab(tester, title);
          final footer = bar(tester);
          final reason = '$title tab';
          final wantLabel = want['current'] as bool
              ? 'Current plan'
              : (want['upgrade'] as bool ? 'Upgrade to $title' : 'Subscribe to $title');
          expect(footer.label, wantLabel, reason: reason);
          expect(footer.onPressed != null, want['enabled'], reason: '$reason enabled');
          final cancelFinder = find.byType(EmployerCancelButton);
          final cancel = want['cancel'] as String;
          expect(cancelFinder, cancel == 'hidden' ? findsNothing : findsOneWidget, reason: '$reason cancel visible');
          if (cancel != 'hidden') {
            final button = tester.widget<EmployerCancelButton>(cancelFinder);
            expect(button.action.isEnabled, cancel == 'available', reason: '$reason cancel enabled');
            expect(button.action.label, cancel == 'cancelled' ? 'Subscription cancelled' : 'Cancel subscription', reason: reason);
          }
          final blocked = !(want['enabled'] as bool) && !(want['current'] as bool);
          expect(
            find.textContaining('Lower plans are not available'),
            blocked ? findsOneWidget : findsNothing,
            reason: '$reason explanation',
          );
        }
      });
    }

    testWidgets('a cancelled plan explains until when it runs', (tester) async {
      statusBody = _statusBody(_caseStatus('active Premium cancelled'));
      await pumpScreen(tester, const EmployerPricingScreen());
      await selectTab(tester, 'Premium');
      expect(find.textContaining('Your plan stays active until'), findsOneWidget);
      expect(find.text('Subscription cancelled'), findsOneWidget);
    });

    testWidgets('Express shows a disabled cancel button with the reason', (tester) async {
      statusBody = _statusBody(_caseStatus('active Basic (sold as Express)'));
      await pumpScreen(tester, const EmployerPricingScreen());
      await selectTab(tester, 'Express');
      expect(find.text('Cancel not available for one-time plans.'), findsOneWidget);
      expect(find.text('Cancel subscription'), findsOneWidget);
    });
  });

  group('cancelling', () {
    Future<void> openConfirm(WidgetTester tester) async {
      await pumpScreen(tester, const EmployerPricingScreen());
      await selectTab(tester, 'Premium');
      await tester.tap(find.byType(EmployerCancelButton));
      await tester.pumpAndSettle();
    }

    int cancelCalls() => requests.where((r) => r.url.path == EmployerEndpoints.cancelSubscription).length;

    testWidgets('asks first and Keep plan sends nothing', (tester) async {
      await openConfirm(tester);
      expect(find.text('Cancel your subscription?'), findsOneWidget);
      expect(find.textContaining('you will retain full access until the end of your current billing period'), findsOneWidget);

      await tester.tap(find.text('Keep plan'));
      await tester.pumpAndSettle();

      expect(cancelCalls(), 0);
      expect(tester.widget<EmployerCancelButton>(find.byType(EmployerCancelButton)).action.isEnabled, isTrue);
    });

    testWidgets('shows a spinner and a disabled button while it runs, then the cancelled state', (tester) async {
      cancelGate = Completer<void>();
      await openConfirm(tester);
      await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Cancel subscription')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      final inFlight = tester.widget<EmployerCancelButton>(find.byType(EmployerCancelButton));
      expect(inFlight.action.state, EmployerCancelState.cancelling);
      expect(inFlight.action.isEnabled, isFalse);
      expect(find.text('Cancelling…'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      cancelGate!.complete();
      await tester.pumpAndSettle();

      expect(cancelCalls(), 1);
      final request = requests.firstWhere((r) => r.url.path == EmployerEndpoints.cancelSubscription);
      expect(request.method, 'POST', reason: 'Indian accounts POST their email');
      expect(request.body, contains('asha.menon@harbour.example'));
      final done = tester.widget<EmployerCancelButton>(find.byType(EmployerCancelButton));
      expect(done.action.state, EmployerCancelState.cancelled);
      expect(done.action.isEnabled, isFalse);
      expect(find.text('Subscription cancelled.'), findsOneWidget, reason: 'toast');
      expect(find.textContaining('Your plan stays active until'), findsOneWidget);
      expect(requests.where((r) => r.url.path == EmployerEndpoints.checkoutStatus).length, greaterThan(1), reason: 'plan status read again');
      expect(find.text('Cancelled'), findsWidgets, reason: 'banner chip');
    });

    testWidgets('a failure shows the error and keeps the button available', (tester) async {
      cancelBody = '{"error_code":500,"message":"Cancel failed upstream","data":{}}';
      await openConfirm(tester);
      await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Cancel subscription')));
      await tester.pumpAndSettle();

      expect(find.text('Cancel failed upstream'), findsOneWidget);
      final button = tester.widget<EmployerCancelButton>(find.byType(EmployerCancelButton));
      expect(button.action.state, EmployerCancelState.available);
    });
  });

  group('checkout entry', () {
    Future<List<String>> openCheckout(WidgetTester tester, String plan, String caseName) async {
      statusBody = _statusBody(_caseStatus(caseName));
      final routes = await pumpScreen(tester, EmployerCheckoutScreen(plan: plan));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump();
      return routes;
    }

    testWidgets('the active plan has no checkout', (tester) async {
      final routes = await openCheckout(tester, 'Premium', 'active Premium');
      expect(routes, contains(EmployerRoutes.pricing));
    });

    testWidgets('a cancelled plan that is still running has no checkout either', (tester) async {
      final routes = await openCheckout(tester, 'Premium', 'active Premium cancelled');
      expect(routes, contains(EmployerRoutes.pricing));
    });

    testWidgets('a lower plan is blocked while a higher one is active', (tester) async {
      final routes = await openCheckout(tester, 'Express', 'active Platinum');
      expect(routes, contains(EmployerRoutes.pricing));
    });

    testWidgets('a higher plan opens', (tester) async {
      final routes = await openCheckout(tester, 'Platinum', 'active Premium');
      expect(routes, isNot(contains(EmployerRoutes.pricing)));
      expect(find.text('Payment summary'), findsOneWidget);
    });

    testWidgets('an expired plan can be bought again', (tester) async {
      final routes = await openCheckout(tester, 'Premium', 'expired Premium');
      expect(routes, isNot(contains(EmployerRoutes.pricing)));
      expect(find.text('Payment summary'), findsOneWidget);
    });
  });
}
