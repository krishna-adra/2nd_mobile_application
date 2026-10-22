import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:second_careers/app/professional/jobs/job_detail_screen.dart';
import 'package:second_careers/components/common/skeleton/job_detail_skeleton.dart';
import 'package:second_careers/components/professional/profile/load_error_view.dart';
import 'package:second_careers/models/professional/job.dart';
import 'package:second_careers/services/api/api_client.dart';
import 'package:second_careers/services/professional/jobs_service.dart';
import 'package:second_careers/store/professional/job_detail_store.dart';
import 'package:second_careers/store/professional/jobs_store.dart';

import '../support/memory_token_storage.dart';

const String _detailPath = '/selected_job_details';
const String _title = 'Business Development Head';

http.Response _json(Map<String, dynamic> body) => http.Response(jsonEncode(body), 200, headers: {'content-type': 'application/json; charset=utf-8'});

class _Harness {
  _Harness() {
    final client = MockClient((request) async {
      if (!request.url.path.endsWith(_detailPath)) return _json({'error_code': 1, 'message': 'n/a'});
      detailCalls++;
      final reply = Completer<http.Response>();
      pending.add(reply);
      return reply.future;
    });
    final service = JobsService(ApiClient(tokens: MemoryTokenStorage(), client: client));
    store = JobDetailStore(service, JobsStore(service));
  }

  late final JobDetailStore store;
  final List<Completer<http.Response>> pending = [];
  int detailCalls = 0;

  void succeed(int index, {String title = _title}) => pending[index].complete(_json({
        'error_code': 0,
        'data': [
          {'id': 7, 'job_title': title, 'company_name': 'Bharat', 'job_desc': 'Lead sales'},
        ],
      }));

  void fail(int index) => pending[index].complete(_json({'error_code': 1, 'message': 'No Data Available'}));
}

Widget _app(_Harness h, {Job? seed}) => ChangeNotifierProvider<JobDetailStore>.value(
      value: h.store,
      child: MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => JobDetailScreen(jobId: 7, seed: seed))),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

void main() {
  const seed = Job(id: 7, feedbackJobId: 7, title: 'Seed title');

  testWidgets('opens on the skeleton at once, then swaps to content with one request', (tester) async {
    final h = _Harness();
    await tester.pumpWidget(_app(h, seed: seed));
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(JobDetailScreen), findsOneWidget);
    expect(find.byType(JobDetailSkeleton), findsOneWidget);
    expect(find.text('Seed title'), findsNothing);

    h.succeed(0);
    await tester.pumpAndSettle();

    expect(find.byType(JobDetailSkeleton), findsNothing);
    expect(find.text(_title), findsWidgets);
    expect(h.detailCalls, 1);
  });

  testWidgets('reopening shows cached content immediately and refreshes silently', (tester) async {
    final h = _Harness();
    await tester.pumpWidget(_app(h));
    await tester.tap(find.text('open'));
    await tester.pump();
    h.succeed(0);
    await tester.pumpAndSettle();
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(JobDetailSkeleton), findsNothing);
    expect(find.text(_title), findsWidgets);
    expect(h.detailCalls, 2);

    h.succeed(1);
    await tester.pumpAndSettle();
    expect(find.text(_title), findsWidgets);
  });

  testWidgets('a failure shows the retry view and Try again fetches once more', (tester) async {
    final h = _Harness();
    await tester.pumpWidget(_app(h));
    await tester.tap(find.text('open'));
    await tester.pump();
    h.fail(0);
    await tester.pumpAndSettle();

    expect(find.byType(LoadErrorView), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pump();
    expect(find.byType(JobDetailSkeleton), findsOneWidget);
    expect(h.detailCalls, 2);

    h.succeed(1);
    await tester.pumpAndSettle();
    expect(find.text(_title), findsWidgets);
  });

  testWidgets('concurrent loads of one id share a single request', (tester) async {
    final h = _Harness();
    unawaited(h.store.load(7));
    unawaited(h.store.load(7));
    await tester.pump();
    expect(h.detailCalls, 1);
    h.succeed(0);
    await tester.pumpAndSettle();
    expect(h.store.job(7)?.title, _title);
  });
}
