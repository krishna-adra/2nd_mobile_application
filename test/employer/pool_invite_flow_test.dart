import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:second_careers/components/employer/pool/pool_invite_sheet.dart';
import 'package:second_careers/models/employer/pool_professional.dart';
import 'package:second_careers/services/employer/employer_pool_service.dart';
import 'package:second_careers/store/employer/pool_candidate_store.dart';

import '../support/recording_client.dart';

const _candidate = PoolProfessional(professionalId: '2C-PR-900117');

void main() {
  late RecordingBackend backend;
  late PoolCandidateStore store;
  var inviteReply = <String, dynamic>{'error_code': 0};

  setUp(() {
    inviteReply = {'error_code': 0};
    backend = RecordingBackend(
      replies: {
        '/fetch_employer_jobs': (_) => {
          'error_code': 0,
          'data': [
            {'id': 7, 'job_title': 'CFO', 'job_status': 'Applied'},
            {'id': 8, 'job_title': 'CHRO', 'job_status': 'opened'},
          ],
        },
        '/invite_by_employer': (_) => inviteReply,
      },
    );
    store = PoolCandidateStore(EmployerPoolService(backend.api));
  });

  test('invite sends the web body and succeeds with no message', () async {
    final error = await store.invite(
      professional: _candidate,
      jobId: '8',
      message: 'Join us',
    );
    expect(error, isNull);
    expect(backend.to('/invite_by_employer').single.json, {
      'professional_id': '900117',
      'job_id': 8,
      'employer_feedback': 'Join us',
      'invite_from': 'pool_page',
    });
  });

  test('a backend error comes back as the message', () async {
    inviteReply = {'error_code': 1, 'message': 'Already invited'};
    expect(
      await store.invite(professional: _candidate, jobId: '8', message: ''),
      'Already invited',
    );
  });

  test('no job sends nothing', () async {
    expect(
      await store.invite(professional: _candidate, jobId: null, message: ''),
      isNotNull,
    );
    expect(backend.to('/invite_by_employer'), isEmpty);
  });

  test('jobs already applied come back marked and not pickable', () async {
    final jobs = await store.inviteJobs('2C-PR-900117');
    expect(jobs.map((j) => j.isApplied), [true, false]);
    expect(jobs.first.label, 'CFO (Applied)');
  });

  testWidgets('Invite without a job shows the error and sends nothing', (
    tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<PoolCandidateStore>.value(
        value: store,
        child: const MaterialApp(
          home: Scaffold(body: PoolInviteSheet(professional: _candidate)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Invite'));
    await tester.pumpAndSettle();
    expect(backend.to('/invite_by_employer'), isEmpty);
    expect(find.text('Invite'), findsOneWidget);
  });
}
