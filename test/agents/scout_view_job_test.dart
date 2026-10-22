import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/app/professional/jobs/jobs_routes.dart';
import 'package:second_careers/components/professional/agents/scout_job_actions.dart';
import 'package:second_careers/models/professional/scout_job.dart';

ScoutJob _job({String source = '2nd Careers Job', String link = '42'}) =>
    ScoutJob(id: 1, title: 'Role', source: source, applyLink: link);

Future<List<Object?>> _tapView(WidgetTester tester, ScoutJob job) async {
  final pushed = <Object?>[];
  await tester.pumpWidget(
    MaterialApp(
      onGenerateRoute: (settings) {
        if (settings.name == JobsRoutes.detail) {
          pushed.add(settings.arguments);
          return MaterialPageRoute<void>(builder: (_) => const Scaffold(body: Text('detail')), settings: settings);
        }
        return MaterialPageRoute<void>(
          builder: (context) => Scaffold(
            body: TextButton(onPressed: () => openScoutJob(context, job), child: const Text('View job')),
          ),
        );
      },
    ),
  );
  await tester.tap(find.text('View job'));
  await tester.pumpAndSettle();
  return pushed;
}

void main() {
  testWidgets('a 2nd Careers job opens the job detail route with its id', (tester) async {
    final pushed = await _tapView(tester, _job());
    expect(pushed, [42]);
    expect(find.text('detail'), findsOneWidget);
  });

  testWidgets('a 2nd Careers job without a usable id shows a message and stays', (tester) async {
    final pushed = await _tapView(tester, _job(link: ''));
    expect(pushed, isEmpty);
    expect(find.text('This job is no longer available.'), findsOneWidget);
  });

  testWidgets('a partner job without a link shows a message', (tester) async {
    final pushed = await _tapView(tester, _job(source: 'Web', link: ''));
    expect(pushed, isEmpty);
    expect(find.text('This job has no link.'), findsOneWidget);
  });

  test('scoutJobId parses positive ids only', () {
    expect(scoutJobId(_job(link: ' 7 ')), 7);
    expect(scoutJobId(_job(link: '0')), isNull);
    expect(scoutJobId(_job(link: 'abc')), isNull);
  });
}
