import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:second_careers/components/employer/applicants/applicant_card.dart';
import 'package:second_careers/models/employer/applicant.dart';
import 'package:second_careers/models/employer/applicant_status.dart';
import 'package:second_careers/models/employer/status_action.dart';
import 'package:second_careers/services/api/api_client.dart';
import 'package:second_careers/services/api/employer_endpoints.dart';
import 'package:second_careers/services/employer/applicants_service.dart';
import 'package:second_careers/store/employer/applicants_store.dart';

import '../support/memory_token_storage.dart';

const Applicant _amy = Applicant(professionalId: '10', firstName: 'Amy', lastName: 'Lee', jobTitle: 'CFO', city: 'Pune');

Widget _card(StatusAction? busy) => MaterialApp(
      home: Scaffold(body: ApplicantCard(applicant: _amy, busyAction: busy, onOpen: () {}, onShortlist: () {}, onReject: () {})),
    );

void main() {
  group('ApplicantsStore busy state', () {
    late Completer<void> gate;
    late ApplicantsStore store;

    setUp(() {
      gate = Completer<void>();
      final api = ApiClient(
        tokens: MemoryTokenStorage(),
        client: MockClient((request) async {
          if (request.url.path == EmployerEndpoints.applicantsDashboard) {
            return http.Response(
              jsonEncode({
                'error_code': 0,
                'message': 'ok',
                'data': {
                  'job_list': [
                    {'id': 1, 'job_title': 'CFO'},
                  ],
                  'candidates_short_desc': [
                    {'professional_id': '10', 'first_name': 'Amy', 'last_name': 'Lee'},
                    {'professional_id': '11', 'first_name': 'Bo', 'last_name': 'Ray'},
                  ],
                },
              }),
              200,
            );
          }
          await gate.future;
          return http.Response(jsonEncode({'error_code': 0, 'message': 'ok', 'data': {}}), 200);
        }),
      );
      store = ApplicantsStore(ApplicantsService(api));
    });

    test('shortlisting one applicant is busy only for that applicant and action', () async {
      await store.load();
      final pending = store.setStatus('10', ApplicantStatus.shortlisted);
      expect(store.busyAction('10'), StatusAction.shortlist);
      expect(store.busyAction('11'), isNull);
      expect(store.isBusy('11'), isFalse);
      gate.complete();
      expect(await pending, isNull);
      expect(store.busyAction('10'), isNull);
    });

    test('rejecting is busy as reject, and an undo started from Reject stays on Reject', () async {
      await store.load();
      final reject = store.setStatus('10', ApplicantStatus.rejected, feedback: 'No fit');
      expect(store.busyAction('10'), StatusAction.reject);
      gate.complete();
      await reject;
      gate = Completer<void>();
      final undo = store.setStatus('11', ApplicantStatus.notReviewed, action: StatusAction.reject);
      expect(store.busyAction('11'), StatusAction.reject);
      gate.complete();
      await undo;
    });
  });

  group('ApplicantCard buttons', () {
    testWidgets('shortlisting spins only Shortlist and leaves Reject inert with its label', (tester) async {
      await tester.pumpWidget(_card(StatusAction.shortlist));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Reject'), findsOneWidget, reason: 'the sibling keeps its label, no spinner');
      expect(find.text('Shortlist'), findsNothing, reason: 'its label is replaced by the spinner');
      final rejectInk = tester.widget<InkWell>(find.ancestor(of: find.text('Reject'), matching: find.byType(InkWell)).first);
      expect(rejectInk.onTap, isNull);
    });

    testWidgets('rejecting spins only Reject', (tester) async {
      await tester.pumpWidget(_card(StatusAction.reject));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Shortlist'), findsOneWidget);
      expect(find.text('Reject'), findsNothing);
      final shortlistInk = tester.widget<InkWell>(find.ancestor(of: find.text('Shortlist'), matching: find.byType(InkWell)).first);
      expect(shortlistInk.onTap, isNull);
    });

    testWidgets('idle shows both labels, no spinner, both tappable', (tester) async {
      await tester.pumpWidget(_card(null));
      expect(find.byType(CircularProgressIndicator), findsNothing);
      final ink = tester.widget<InkWell>(find.ancestor(of: find.text('Reject'), matching: find.byType(InkWell)).first);
      expect(ink.onTap, isNotNull);
    });
  });
}
