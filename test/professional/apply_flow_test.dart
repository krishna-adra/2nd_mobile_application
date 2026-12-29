import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/models/professional/apply_check.dart';
import 'package:second_careers/models/professional/job.dart';
import 'package:second_careers/components/professional/jobs/apply/apply_resume_section.dart';
import 'package:second_careers/models/professional/job_formatting.dart';
import 'package:second_careers/services/api/api_exception.dart';
import 'package:second_careers/services/professional/resume_apply_service.dart';
import 'package:second_careers/utils/text_pdf.dart';
import 'package:second_careers/validate/professional/job_validators.dart';

import '../support/recording_client.dart';

void main() {
  group('apply/check parsing', () {
    test('reads resumes, the 2C resume and readiness flags', () {
      final check = ApplyCheck.fromJson({
        'ready': true,
        'max': 3,
        'selected_tailored_id': 'v2',
        'original_ready': false,
        'original_not_ready_reason': 'Too little text.',
        'job_open': false,
        'already_applied': true,
        'generated': {'name': 'Me.pdf', 'created': '1 Dec'},
        'tailored': [
          {'id': 'v1', 'title': 'Lead', 'created': '2 Dec', 'file_name': 'lead.pdf'},
          {'id': 'v2', 'title': 'Head', 'ready': false, 'not_ready_reason': 'Missing skills.'},
        ],
      });
      expect(check.max, 3);
      expect(check.selectedTailoredId, 'v2');
      expect(check.originalReady, isFalse);
      expect(check.jobOpen, isFalse);
      expect(check.alreadyApplied, isTrue);
      expect(check.generated?.name, 'Me.pdf');
      expect(check.tailored.first.label, 'lead.pdf');
      expect(check.tailored.last.label, 'Customised for Head');
      expect(check.tailored.last.ready, isFalse);
    });

    test('defaults are ready and open when the backend sends nothing', () {
      final check = ApplyCheck.fromJson(const {});
      expect(check.ready && check.jobOpen && check.originalReady, isTrue);
      expect(check.tailored, isEmpty);
      expect(check.generated, isNull);
      expect(check.selectedTailoredId, isNull);
    });

    test('preview adds the sample and the field check', () {
      final check = ApplyCheck.fromJson({
        'sample': {
          'about': 'Hello',
          'relevant': ['a', 'b'],
        },
        'field_check': {
          'message': 'Close',
          'match': 'partial',
          'requirements': [
            {'text': 'Python', 'status': 'met', 'evidence': 'Led a team'},
            {'text': 'Go', 'status': 'missing'},
          ],
        },
      });
      expect(check.sample?.relevant, ['a', 'b']);
      expect(check.fieldCheck?.tagText, 'Partial match');
      expect(check.fieldCheck?.withStatus('met').single.evidence, 'Led a team');
      expect(check.fieldCheck?.withStatus('missing').length, 1);
    });
  });

  group('match levels', () {
    String tag(Map<String, dynamic> json) => ApplyFieldCheck.fromJson(json).tagText;

    test('good, partial and none map to their tags; full is an older good', () {
      expect(tag({'match': 'good'}), 'Good match');
      expect(tag({'match': 'full'}), 'Good match');
      expect(tag({'match': 'partial'}), 'Partial match');
      expect(tag({'match': 'none'}), 'Not a close match');
      expect(tag({}), 'Not a close match');
      expect(tag({'match': 'weird'}), 'Partial match');
    });

    test('not close hides the sample; blocked is advice only', () {
      expect(ApplyFieldCheck.fromJson({'match': 'none'}).isNotClose, isTrue);
      expect(ApplyFieldCheck.fromJson({'match': 'good'}).isNotClose, isFalse);
    });

    test('older backend missing items are merged', () {
      final f = ApplyFieldCheck.fromJson({
        'missing_skills': ['SQL'],
        'missing_experience': ['5 years'],
      });
      expect(f.missing, ['SQL', '5 years']);
    });
  });

  group('resume choice', () {
    test('kinds follow the web tracking labels', () {
      expect(const ApplyResumeChoice(useExisting: true, tailoredId: 'v1').kind, ApplyResumeKind.customised);
      expect(const ApplyResumeChoice(useExisting: true, useGenerated: true).kind, ApplyResumeKind.generated);
      expect(const ApplyResumeChoice(useExisting: true).kind, ApplyResumeKind.original);
      expect(const ApplyResumeChoice(hasNewFile: true).kind, ApplyResumeKind.newUpload);
      expect(const ApplyResumeChoice().kind, ApplyResumeKind.none);
      expect(applyResumeLabel(ApplyResumeKind.generated), '2c_resume');
      expect(applyResumeLabel(ApplyResumeKind.customised), 'customised');
    });

    test('only customised and 2C resumes are prepared at apply time', () {
      expect(const ApplyResumeChoice(useExisting: true, tailoredId: 'v1').needsPreparing, isTrue);
      expect(const ApplyResumeChoice(useExisting: true, useGenerated: true).needsPreparing, isTrue);
      expect(const ApplyResumeChoice(useExisting: true).needsPreparing, isFalse);
    });
  });

  group('apply requests', () {
    late RecordingBackend backend;
    late ResumeApplyService service;

    setUp(() {
      backend = RecordingBackend(
        replies: {
          '/resume_agent/apply/check': (_) => {
            'error_code': 200,
            'data': {'ready': true},
          },
          '/resume_agent/apply/gate': (_) => {
            'error_code': 200,
            'data': {'active': true},
          },
          '/resume_agent/apply/used': (_) => {
            'error_code': 200,
            'data': {'resume_name': 'cv.pdf'},
          },
          '/resume_agent/apply/resume': (_) => {
            'error_code': 200,
            'data': {'resume_name': 'made.pdf'},
          },
          '/generate_cover_letter': (_) => {'error_code': 0, 'data': 'Dear team', 'note': 'Check dates'},
        },
      );
      service = ResumeApplyService(backend.api);
    });

    test('check body: job id, optional preview, part and resume id (200 is success)', () async {
      await service.check(5);
      await service.check(5, preview: true, part: 'field');
      await service.check(5, resumeId: 'v9');
      final bodies = backend.to('/resume_agent/apply/check').map((r) => r.json).toList();
      expect(bodies[0], {'job_id': 5});
      expect(bodies[1], {'job_id': 5, 'preview': true, 'part': 'field'});
      expect(bodies[2], {'job_id': 5, 'resume_id': 'v9'});
    });

    test('a failed check throws the backend message', () async {
      backend.replies['/resume_agent/apply/check'] = (_) => {'error_code': 500, 'message': 'Nope'};
      expect(() => service.check(5), throwsA(isA<ApiException>()));
    });

    test('gate, used and prepare', () async {
      expect(await service.gate(), isTrue);
      expect(await service.usedResume(5), 'cv.pdf');
      expect(await service.prepareResume(versionId: 'v1'), 'made.pdf');
      expect(await service.prepareResume(generated: true), 'made.pdf');
      expect(backend.to('/resume_agent/apply/used').single.json, {'job_id': 5});
      final prepare = backend.to('/resume_agent/apply/resume');
      expect(prepare[0].json, {'version_id': 'v1'});
      expect(prepare[1].json, {'version_id': null, 'generated': true});
    });

    test('prepare failure throws the friendly message', () async {
      backend.replies['/resume_agent/apply/resume'] = (_) => {'error_code': 200, 'data': {}};
      await expectLater(
        service.prepareResume(versionId: 'v1'),
        throwsA(isA<ApiException>().having((e) => e.message, 'message', contains('couldn’t prepare'))),
      );
    });

    test('cover letter draft returns text and the note for the user', () async {
      final draft = await service.draftCoverLetter(companyName: 'Acme', jobTitle: 'Lead', jobDesc: 'Do things');
      expect(draft.text, 'Dear team');
      expect(draft.note, 'Check dates');
      expect(backend.to('/generate_cover_letter').single.json, {
        'company_name': 'Acme',
        'job_title': 'Lead',
        'job_desc': 'Do things',
      });
    });

    test('analytics events post to the track endpoint', () async {
      await service.track('apply_popup_shown', {'job_id': 5, 'match': 'good'});
      expect(backend.to('/resume_agent/track').single.json, {
        'event': 'apply_popup_shown',
        'properties': {'job_id': 5, 'match': 'good'},
      });
    });
  });

  group('apply validation', () {
    Map<String, String> run({bool tailored = false, String existing = ''}) => validateApplyJob(
      jobId: 5,
      requiresResume: true,
      existingResume: existing,
      answers: const [],
      hasTailoredResume: tailored,
    );

    test('a customised or 2C resume stands in for the saved one', () {
      expect(run(), contains('user_resume'));
      expect(run(tailored: true), isEmpty);
    });

    test('error toast text follows the web', () {
      expect(applyErrorMessage({'user_resume': 'x', 'cover_letter_file': 'y'}), 'Please upload your resume and cover letter');
      expect(applyErrorMessage({'resume': 'x'}), 'Please upload your resume');
      expect(applyErrorMessage({'cover_letter_file': 'y'}), 'Please upload your cover letter');
      expect(applyErrorMessage({'question_0': 'z'}), 'Please fill in all fields');
    });
  });

  group('resume headings', () {
    test('heading depends on what the user can choose', () {
      expect(applyResumeHeading(hasCustomised: true, hasGenerated: false), startsWith('Choose a customised resume'));
      expect(applyResumeHeading(hasCustomised: false, hasGenerated: true), 'Choose a resume to submit your application');
      expect(applyResumeHeading(hasCustomised: false, hasGenerated: false), 'Please upload a resume');
    });
  });

  group('cover letter pdf', () {
    test('plain text strips the editor markup', () {
      expect(coverLetterPlainText('<p>Hi</p><p>there</p>'), 'Hi\nthere');
      expect(coverLetterPlainText('Hi<br/>there'), 'Hi\nthere');
    });

    test('wraps long lines and keeps blank lines', () {
      final lines = wrapPdfText('${'word ' * 40}\n\nend', maxChars: 30);
      expect(lines.every((l) => l.length <= 30), isTrue);
      expect(lines, contains(''));
      expect(lines.last, 'end');
    });

    test('is a well formed single or multi page PDF', () {
      final small = latin1.decode(textToPdf('Dear team (hello) \\ back'));
      expect(small.startsWith('%PDF-1.4'), isTrue);
      expect(small.trimRight().endsWith('%%EOF'), isTrue);
      expect(small, contains('\\(hello\\)'));
      expect(small, contains('/Count 1'));
      final long = latin1.decode(textToPdf(List.filled(200, 'line').join('\n')));
      expect(long, isNot(contains('/Count 1 ')));
    });
  });

  group('external job details', () {
    Job job(Map<String, dynamic> extra) => Job.fromJson({'id': 1, 'job_title': 'x', ...extra});

    test('seniority and functional specification show for external jobs; nan is hidden', () {
      final details = job({'seniority': 'Senior', 'functional_specification': 'Ops, Finance', 'functional_specification_others': 'nan'}).externalDetails;
      expect(details.map((d) => d.title), ['Seniority', 'Functional Specification']);
      expect(details.last.values, ['Ops', 'Finance']);
      expect(job({'seniority': 'nan'}).externalDetails, isEmpty);
    });

    test('sponsored jobs have none', () {
      expect(job({'pricing_category': 'paid', 'seniority': 'Senior'}).externalDetails, isEmpty);
    });
  });
}
