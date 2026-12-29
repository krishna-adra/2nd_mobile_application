import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/models/professional/resume_builder/conversation_models.dart';
import 'package:second_careers/models/professional/resume_builder/generated_resume.dart';
import 'package:second_careers/models/professional/resume_builder/tailor_models.dart';
import 'package:second_careers/services/professional/profile_service.dart';
import 'package:second_careers/services/professional/resume_builder_service.dart';
import 'package:second_careers/services/professional/resume_tailor_service.dart';
import 'package:second_careers/store/professional/profile_resume_store.dart';
import 'package:second_careers/validate/common/file_rules.dart';
import 'package:second_careers/validate/professional/private_details_rules.dart';

import '../support/recording_client.dart';

Map<String, dynamic> _generated({bool pending = false}) => {
  'error_code': 200,
  'data': {
    'generated_resume': 'professional/resume/navi.pdf',
    'generated_resume_name': 'Priya_Resume.pdf',
    'generated_resume_date': '12 Dec 2026, 4:05 PM',
    'formats': ['pdf', 'docx', 'txt'],
    'ats': {
      'summary': {'pending': pending},
    },
  },
};

void main() {
  group('compact pay text', () {
    test('formats a range in the profile currency', () {
      const d = PrivateDetails(
        noticePeriod: '',
        payMin: 140000,
        payMax: 160000,
        currency: 'USD',
        period: 'Year',
      );
      expect(d.payText, r'$140K - $160K a Year');
    });

    test('one figure when equal or one is missing', () {
      PrivateDetails of(num? lo, num? hi) => PrivateDetails(
        noticePeriod: '',
        payMin: lo,
        payMax: hi,
        currency: 'INR',
        period: 'Month',
      );
      expect(of(50000, 50000).payText, '₹50K a Month');
      expect(of(null, 1500000).payText, '₹1.5M a Month');
      expect(of(800, null).payText, '₹800 a Month');
      expect(of(null, null).payText, '');
    });

    test('rounds to one decimal and promotes 999.96K to 1M', () {
      expect(formatCompactPay(999960, 'USD'), r'$1M');
      expect(formatCompactPay(1250, 'GBP'), '£1.3K');
      expect(formatCompactPay(1000, 'AED'), 'AED1K');
    });

    test('an empty period reads Year', () {
      final d = PrivateDetails.fromJson({'pay_min': 1000, 'currency': 'EUR'});
      expect(d.payText, '€1K a Year');
    });
  });

  group('private details validation', () {
    test('empty is fine and numbers are read', () {
      expect(checkPay('', ' ').error, isNull);
      final ok = checkPay('100', '200.5');
      expect((ok.low, ok.high, ok.error), (100, 200.5, null));
    });

    test('non numbers and negatives say to enter a number', () {
      expect(checkPay('abc', '').error, kPayNotNumberError);
      expect(checkPay('', '-5').error, 'Please enter the pay as a number.');
    });

    test('maximum below minimum is refused', () {
      expect(
        checkPay('200', '100').error,
        'The maximum cannot be lower than the minimum.',
      );
      expect(checkPay('100', '100').error, isNull);
    });

    test('a stored notice outside the list is put first', () {
      const options = ['Immediate', '15 days'];
      expect(noticeOptionsFor('20 days', options), [
        '20 days',
        'Immediate',
        '15 days',
      ]);
      expect(noticeOptionsFor('15 days', options), options);
      expect(noticeOptionsFor('', options), options);
    });
  });

  group('models', () {
    test('generated resume parsing', () {
      final r = GeneratedResume.fromJson(
        _generated(pending: true)['data'] as Map<String, dynamic>,
      );
      expect(r.exists, isTrue);
      expect(r.dateLabel, '12 Dec 2026');
      expect(r.atsPending, isTrue);
      expect(r.otherFormats, ['docx', 'txt']);
      expect(r.hasPlainText, isTrue);
    });

    test('no formats means PDF only, no resume means empty', () {
      final r = GeneratedResume.fromJson({'generated_resume': 'a.pdf'});
      expect(r.availableFormats, ['pdf']);
      expect(r.otherFormats, isEmpty);
      expect(r.hasPlainText, isFalse);
      expect(GeneratedResume.empty.exists, isFalse);
    });

    test('customised version keeps the file name', () {
      final v = TailoredVersion.fromJson({
        'id': 7,
        'title': 'PM',
        'created': '1 Dec',
        'file_name': 'Priya_Resume_PM',
      });
      expect((v.id, v.fileName), ('7', 'Priya_Resume_PM'));
    });

    test('download picks the file of the asked format', () {
      const d = TailorDownload(
        files: {'pdf': 'a.pdf', 'docx': 'a.docx'},
        view: null,
      );
      expect(d.requestedPath, 'a.pdf');
      expect(d.withFormat('docx').requestedPath, 'a.docx');
      expect(d.withFormat('txt').requestedPath, isNull);
    });

    test('video rule accepts mp4 only', () {
      expect(
        validatePickedFile(
          name: 'a.MP4',
          size: 1,
          rule: FileRules.profileVideo,
        ),
        isNull,
      );
      expect(
        validatePickedFile(
          name: 'a.mov',
          size: 1,
          rule: FileRules.profileVideo,
        ),
        isNotNull,
      );
    });
  });

  group('requests', () {
    late RecordingBackend backend;

    setUp(() => backend = RecordingBackend());

    test('generated resume is a GET and failures give the empty state', () async {
      backend.replies['/resume_agent/generated_resume'] = (_) => _generated();
      final service = ResumeBuilderService(backend.api);
      final r = await service.generatedResume();
      expect(backend.requests.single.method, 'GET');
      expect(r.name, 'Priya_Resume.pdf');

      backend.replies['/resume_agent/generated_resume'] = (_) => {
        'error_code': 400,
        'message': 'no',
      };
      expect((await service.generatedResume()).exists, isFalse);
    });

    test('download posts accuracy and format', () async {
      backend.replies['/resume_agent/download'] = (_) => {
        'error_code': 200,
        'data': {'generated_resume': 'x.docx'},
      };
      final path = await ResumeBuilderService(
        backend.api,
      ).downloadGenerated('docx');
      expect(path, 'x.docx');
      expect(backend.requests.single.json, {
        'accuracy_confirmed': true,
        'format': 'docx',
      });
    });

    test('private details save sends the five fields', () async {
      backend.replies['/resume_agent/private_details/save'] = (_) => {
        'error_code': 200,
      };
      await ResumeBuilderService(backend.api).savePrivateDetails(
        const PrivateDetails(
          noticePeriod: '30 days',
          payMin: 1,
          payMax: 2,
          currency: 'USD',
          period: 'Month',
        ),
      );
      expect(backend.requests.single.json, {
        'notice_period': '30 days',
        'pay_min': 1,
        'pay_max': 2,
        'currency': 'USD',
        'period': 'Month',
      });
    });

    test('customised list parses versions', () async {
      backend.replies['/resume_agent/tailor/list'] = (_) => {
        'error_code': 200,
        'data': {
          'versions': [
            {'id': 'a', 'title': 'PM', 'created': '1 Dec', 'file_name': 'f'},
          ],
        },
      };
      final list = await ResumeTailorService(backend.api).list();
      expect(list.single.title, 'PM');
      expect(backend.requests.single.json, isEmpty);
    });

    test('video delete uses the web endpoint', () async {
      await ProfileService(backend.api).deleteVideo();
      expect(backend.requests.single.path, '/delete_professional_intro_video');
    });
  });

  group('store', () {
    late RecordingBackend backend;
    late ProfileResumeStore store;

    setUp(() {
      backend = RecordingBackend(
        replies: {
          '/resume_agent/generated_resume': (_) => _generated(),
          '/resume_agent/tailor/list': (_) => {
            'error_code': 200,
            'data': {
              'versions': [
                {'id': 'a', 'title': 'PM', 'created': '1 Dec'},
              ],
            },
          },
          '/resume_agent/download': (_) => {
            'error_code': 200,
            'data': {'generated_resume': 'x.pdf'},
          },
        },
      );
      store = ProfileResumeStore(
        ResumeBuilderService(backend.api),
        ResumeTailorService(backend.api),
        atsRefreshDelay: const Duration(milliseconds: 20),
      );
    });

    tearDown(() => store.dispose());

    test('starts on Your Resume with nothing loaded', () {
      expect(store.tab, ResumeTab.original);
      expect(store.generated, isNull);
      expect(store.versions, isNull);
      expect(store.isDetailsLoading, isTrue);
      expect(ResumeTab.values.map((t) => t.label), [
        'Your Resume',
        '2C Resume',
        'Customised Resume',
      ]);
    });

    test('opening 2C Resume loads it, blank while loading', () async {
      await store.loadGenerated();
      expect(store.generated?.name, 'Priya_Resume.pdf');
      store.selectTab(ResumeTab.generated);
      expect(store.generated, isNull);
      await Future<void>.delayed(const Duration(milliseconds: 5));
      expect(store.generated?.name, 'Priya_Resume.pdf');
    });

    test('pending ATS asks again after the delay, then stops', () async {
      var calls = 0;
      backend.replies['/resume_agent/generated_resume'] = (_) {
        calls++;
        return _generated(pending: calls == 1);
      };
      store.selectTab(ResumeTab.generated);
      await Future<void>.delayed(const Duration(milliseconds: 150));
      expect(calls, 2);
      expect(store.generated?.atsPending, isFalse);
    });

    test('customised load failure gives an empty list and a message', () async {
      backend.replies['/resume_agent/tailor/list'] = (_) => {
        'error_code': 500,
        'message': 'Boom',
      };
      final error = await store.loadTailored();
      expect(error, 'Boom');
      expect(store.versions, isEmpty);
    });

    test('details failure shows not added yet (null)', () async {
      backend.replies['/resume_agent/private_details'] = (_) => {
        'error_code': 500,
      };
      await store.loadDetails();
      expect(store.details, isNull);
      expect(store.isDetailsLoading, isFalse);
      backend.replies['/resume_agent/private_details'] = (_) => {
        'error_code': 200,
        'data': {'notice_period': '15 days', 'pay_min': 10},
      };
      await store.loadDetails();
      expect(store.details?.noticePeriod, '15 days');
    });

    test('download marks only that format busy and tracks it', () async {
      final seen = <String>[];
      final error = await store.downloadGenerated(
        'docx',
        save: (path) async {
          seen
            ..add(path)
            ..add(store.downloadFormat);
        },
      );
      expect(error, isNull);
      expect(seen, ['x.pdf', 'docx']);
      expect(store.isDownloading, isFalse);
      final track = backend.to('/resume_agent/track').single.json;
      expect(track['event'], 'download');
      expect(track['properties'], {'format': 'docx', 'place': 'profile_page'});
    });

    test('save details surfaces the server error', () async {
      const d = PrivateDetails.empty;
      backend.replies['/resume_agent/private_details/save'] = (_) => {
        'error_code': 200,
      };
      expect(await store.saveDetails(d), isNull);
      backend.replies['/resume_agent/private_details/save'] = (_) => {
        'error_code': 400,
        'message': 'Nope',
      };
      expect(await store.saveDetails(d), 'Nope');
    });
  });
}
