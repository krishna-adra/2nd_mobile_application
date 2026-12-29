import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/services/professional/jobs_service.dart';
import 'package:second_careers/services/professional/sil_service.dart';

import '../support/recording_client.dart';

void main() {
  late RecordingBackend backend;
  late SilService sil;

  setUp(() {
    backend = RecordingBackend();
    sil = SilService(backend.api, readToken: () async => 'tok');
  });

  group('payloads', () {
    test('event body matches the web', () {
      expect(
        SilService.eventBody('item_clicked', 7, properties: {'search_id': 's1'}, sil: {'surface': 'all_jobs', 'position': 3}),
        {
          'event': 'item_clicked',
          'job_id': 7,
          'properties': {'search_id': 's1'},
          'sil': {'surface': 'all_jobs', 'position': 3},
        },
      );
      expect(SilService.sessionEndBody('logout'), {'reason': 'logout'});
    });

    test('list position counts from zero across pages', () {
      expect(SilService.listPosition(4), 4);
      expect(SilService.listPosition(2, pageNumber: 1, pageSize: 10), 12);
    });
  });

  group('click tracking', () {
    test('a tap is taken once for the details request', () {
      sil.recordClick(jobId: 7, surface: silSurfaceAll, position: 3);
      expect(sil.takeClick(7), {'surface': 'all_jobs', 'position': 3, 'user_click': true});
      expect(sil.takeClick(7), isNull);
      expect(sil.takeClick(8), isNull);
    });

    test('context names the surface and position only for the clicked job', () {
      sil.recordClick(jobId: 7, surface: silSurfaceRecommended, position: 1);
      expect(sil.context(7), {'surface': 'recommended_jobs', 'position': 1});
      expect(sil.context(8), <String, dynamic>{});
      expect(sil.context(8, surface: silSurfaceSaved), {'surface': 'saved_jobs'});
      expect(sil.context(7, surface: 'other'), {'surface': 'recommended_jobs', 'position': 1});
    });
  });

  group('requests', () {
    test('events and session end post to the SIL endpoints', () async {
      await sil.sendEvent(silEventApplyClicked, 9, properties: {'apply_type': 'on_site'}, sil: {'surface': 'all_jobs'});
      await sil.sendSessionEnd(silReasonLogout, token: 'old');
      expect(backend.to('/sil/events').single.json, {
        'event': 'apply_clicked',
        'job_id': 9,
        'properties': {'apply_type': 'on_site'},
        'sil': {'surface': 'all_jobs'},
      });
      expect(backend.to('/sil/session_end').single.json, {'reason': 'logout'});
    });

    test('nothing is sent without a token', () async {
      final signedOut = SilService(backend.api, readToken: () async => null);
      await signedOut.sendEvent(silEventItemClicked, 1);
      expect(backend.requests, isEmpty);
    });

    test('a failing call never throws', () async {
      final broken = SilService(backend.api, readToken: () async => throw StateError('no storage'));
      await broken.sendEvent(silEventItemClicked, 1);
    });
  });

  group('actions carry the SIL context', () {
    test('save and details include sil; plain service does not', () async {
      final withSil = JobsService(backend.api, sil: sil);
      sil.recordClick(jobId: 5, surface: silSurfaceAll, position: 2);
      backend.replies['/selected_job_details'] = (_) => {
        'error_code': 0,
        'data': [
          {'id': 5, 'job_title': 'x'},
        ],
      };
      await withSil.fetchDetail(5);
      await withSil.save(5);
      expect(backend.to('/selected_job_details').single.json['sil'], {'surface': 'all_jobs', 'position': 2, 'user_click': true});
      expect(backend.to('/professional_job_save').single.json['sil'], {'surface': 'all_jobs', 'position': 2});

      final plain = JobsService(backend.api);
      await plain.save(6);
      expect(backend.to('/professional_job_save').last.json, {'job_id': 6});
    });
  });
}
