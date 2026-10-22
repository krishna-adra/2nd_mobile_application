import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:second_careers/app/employer/notifications/employer_notifications_screen.dart';
import 'package:second_careers/app/professional/agents/scout_past_searches_screen.dart';
import 'package:second_careers/app/professional/help/help_screen.dart';
import 'package:second_careers/app/professional/jobs/job_detail_screen.dart';
import 'package:second_careers/app/professional/learn/on_demand_screen.dart';
import 'package:second_careers/app/professional/notifications/notifications_screen.dart';
import 'package:second_careers/services/api/api_client.dart';
import 'package:second_careers/services/api/api_endpoints.dart';
import 'package:second_careers/services/professional/chatbot_service.dart';
import 'package:second_careers/services/professional/help_service.dart';
import 'package:second_careers/services/professional/jobs_service.dart';
import 'package:second_careers/services/professional/learning_service.dart';
import 'package:second_careers/services/professional/notifications_service.dart';
import 'package:second_careers/services/professional/scout_service.dart';
import 'package:second_careers/store/employer/employer_notifications_store.dart';
import 'package:second_careers/store/professional/chatbot_store.dart';
import 'package:second_careers/store/professional/help_store.dart';
import 'package:second_careers/store/professional/job_detail_store.dart';
import 'package:second_careers/store/professional/jobs_store.dart';
import 'package:second_careers/store/professional/notifications_store.dart';
import 'package:second_careers/store/professional/on_demand_store.dart';
import 'package:second_careers/store/professional/scout_archive_store.dart';
import 'package:second_careers/stylesheet/app_theme.dart';

import '../support/memory_token_storage.dart';

const double _kPull = 400;
const String _kFailure = 'Backend is down';

/// A backend whose answers can be held back (to look at the spinner), changed
/// and failed, with a count of the calls per path.
class _Gateway {
  _Gateway(this.path, this.build, this.text) {
    api = ApiClient(
      tokens: MemoryTokenStorage(),
      client: MockClient((request) {
        if (request.url.path != path) return Future.value(_response(_ok(null)));
        calls++;
        if (!isHeld) return Future.value(_answer());
        final pending = Completer<http.Response>();
        _pending.add(pending);
        return pending.future;
      }),
    );
  }

  final String path;
  final Object? Function(String text) build;

  /// What the screen's content says in the next successful answer.
  String text;
  late final ApiClient api;
  int calls = 0;
  bool isHeld = false;
  bool isFailing = false;
  final List<Completer<http.Response>> _pending = [];

  static http.Response _response(Map<String, Object?> body) => http.Response(
    jsonEncode(body),
    200,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );

  static Map<String, Object?> _ok(Object? data) => {
    'error_code': 0,
    'message': 'ok',
    'data': data,
  };

  http.Response _answer() => isFailing
      ? _response({'error_code': 1, 'message': _kFailure})
      : _response(_ok(build(text)));

  /// Answers every held request with the current reply.
  void release() {
    isHeld = false;
    for (final pending in _pending) {
      pending.complete(_answer());
    }
    _pending.clear();
  }
}

/// One screen under test: how to build it on a [_Gateway] and what its
/// content says before and after a refresh.
class _Scenario {
  _Scenario({
    required this.name,
    required this.path,
    required this.before,
    required this.after,
    required this.providers,
    required this.screen,
    required this.reply,
  });

  final String name;
  final String path;
  final String before;
  final String after;
  final Object? Function(String text) reply;
  final List<SingleChildWidget> Function(ApiClient api) providers;
  final Widget screen;
}

Map<String, Object?> _notification(String text) => {
  'id': text,
  'msg': text,
  'relative_time': '1 hour ago',
  'view_status': 'N',
};

final List<_Scenario> _scenarios = [
  _Scenario(
    name: 'notifications',
    path: ApiEndpoints.professionalNotifications,
    before: 'Alpha note',
    after: 'Beta note',
    reply: (text) => [_notification(text)],
    providers: (api) => [
      ChangeNotifierProvider(
        create: (_) => NotificationsStore(NotificationsService(api)),
      ),
    ],
    screen: const NotificationsScreen(),
  ),
  _Scenario(
    name: 'employer notifications',
    path: ApiEndpoints.professionalNotifications,
    before: 'Alpha note',
    after: 'Beta note',
    reply: (text) => [_notification(text)],
    providers: (api) => [
      ChangeNotifierProvider(
        create: (_) => EmployerNotificationsStore(NotificationsService(api)),
      ),
    ],
    screen: const EmployerNotificationsScreen(),
  ),
  _Scenario(
    name: 'help videos',
    path: ApiEndpoints.helpVideosDetails,
    before: 'Alpha video',
    after: 'Beta video',
    reply: (text) => [
      {'id': 1, 'title': text, 'description': 'How it works', 'url': ''},
    ],
    providers: (api) => [
      ChangeNotifierProvider(create: (_) => HelpStore(HelpService(api))),
      ChangeNotifierProvider(create: (_) => ChatbotStore(ChatbotService(api))),
    ],
    screen: const HelpScreen(),
  ),
  _Scenario(
    name: 'on demand',
    path: ApiEndpoints.professionalCommunity,
    before: 'Alpha talk',
    after: 'Beta talk',
    reply: (text) => [
      {
        'posts': [
          {'id': 1, 'title': text, 'share_url': ''},
        ],
      },
    ],
    providers: (api) => [
      ChangeNotifierProvider(
        create: (_) => OnDemandStore(LearningService(api)),
      ),
    ],
    screen: const OnDemandScreen(),
  ),
  _Scenario(
    name: 'job detail',
    path: ApiEndpoints.selectedJobDetails,
    before: 'Alpha job',
    after: 'Beta job',
    reply: (text) => [
      {'id': 7, 'job_title': text, 'company_name': 'Bharat'},
    ],
    providers: (api) => [
      ChangeNotifierProvider(
        create: (_) {
          final service = JobsService(api);
          return JobDetailStore(service, JobsStore(service));
        },
      ),
    ],
    screen: const JobDetailScreen(jobId: 7),
  ),
  _Scenario(
    name: 'scout past searches',
    path: ApiEndpoints.jobScoutResults,
    before: 'Alpha role, Pune',
    after: 'Beta role, Pune',
    reply: (text) => {
      'total_pages': 1,
      'days': [
        {
          'date': '1 Oct 2026',
          'searches': [
            {
              'job_role': text.split(',').first,
              'location': 'Pune',
              'job_type': '',
              'search_id': '1',
              'results': <Object>[],
            },
          ],
        },
      ],
    },
    providers: (api) => [
      ChangeNotifierProvider(
        create: (_) => ScoutArchiveStore(ScoutService(api)),
      ),
    ],
    screen: const ScoutPastSearchesScreen(),
  ),
];

Future<_Gateway> _pump(
  WidgetTester tester,
  _Scenario s, {
  bool isFailing = false,
}) async {
  final gateway = _Gateway(s.path, s.reply, s.before)..isFailing = isFailing;
  tester.view.physicalSize = const Size(390, 844) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MultiProvider(
      providers: s.providers(gateway.api),
      child: MaterialApp(theme: AppTheme.light, home: s.screen),
    ),
  );
  await tester.pumpAndSettle();
  return gateway;
}

/// Drags the primary scrollable down and lets the indicator reach "refreshing".
Future<void> _pull(WidgetTester tester) async {
  final scrollable = find
      .descendant(
        of: find.byType(RefreshIndicator),
        matching: find.byType(Scrollable),
      )
      .first;
  await tester.drag(scrollable, const Offset(0, _kPull));
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  for (final s in _scenarios) {
    group(s.name, () {
      testWidgets('pull down re-calls the endpoint, spins until it answers, '
          'then shows the new content', (tester) async {
        final gateway = await _pump(tester, s);
        expect(find.textContaining(s.before), findsWidgets);
        final first = gateway.calls;

        gateway.isHeld = true;
        gateway.text = s.after;
        await _pull(tester);
        expect(gateway.calls, first + 1);
        expect(find.byType(RefreshProgressIndicator), findsOneWidget);
        expect(
          find.textContaining(s.before),
          findsWidgets,
          reason: 'the old content stays while the call runs',
        );

        gateway.release();
        await tester.pumpAndSettle();
        expect(find.byType(RefreshProgressIndicator), findsNothing);
        expect(find.textContaining(s.after), findsWidgets);
        expect(find.textContaining(s.before), findsNothing);
      });

      testWidgets('a failed refresh keeps the old content and toasts the '
          'error', (tester) async {
        final gateway = await _pump(tester, s);
        gateway.isFailing = true;
        await _pull(tester);
        await tester.pumpAndSettle();
        expect(find.textContaining(s.before), findsWidgets);
        expect(find.widgetWithText(SnackBar, _kFailure), findsOneWidget);
      });

      testWidgets('the error state can be pulled down to retry', (
        tester,
      ) async {
        final gateway = await _pump(tester, s, isFailing: true);
        expect(find.textContaining(_kFailure), findsWidgets);
        final first = gateway.calls;

        gateway.isFailing = false;
        await _pull(tester);
        await tester.pumpAndSettle();
        expect(gateway.calls, greaterThan(first));
        expect(find.textContaining(s.before), findsWidgets);
      });
    });
  }
}
