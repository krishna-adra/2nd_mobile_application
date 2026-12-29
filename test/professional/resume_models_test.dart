import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/components/professional/agents/resume/resume_option_chips.dart';
import 'package:second_careers/components/professional/agents/resume/resume_page_images.dart';
import 'package:second_careers/models/professional/resume_builder/conversation_models.dart';
import 'package:second_careers/models/professional/resume_builder/resume_agent_reply.dart';
import 'package:second_careers/models/professional/resume_builder/resume_dates.dart';
import 'package:second_careers/models/professional/resume_builder/resume_file_name.dart';
import 'package:second_careers/models/professional/resume_builder/tailor_models.dart';
import 'package:second_careers/services/professional/resume_builder_service.dart';
import 'package:second_careers/validate/professional/resume_builder_edit.dart';

void main() {
  group('ResumeAgentReply', () {
    final json = {
      'session_id': 's1',
      'needs_start': true,
      'start_options': [
        {'mode': 'upload', 'label': 'Upload'},
      ],
      'messages': [
        {'role': 'assistant', 'content': 'Hi', 'input': {'type': 'choices', 'options': ['A']}},
      ],
      'templates': [
        {'key': 'classic', 'name': 'Classic', 'description': 'd'},
        {'name': 'no key'},
      ],
      'template': 'classic',
      'profile': {'first_name': 'Priya'},
      'profile_percentage': 72,
      'percentage_missing': [
        {'label': 'About', 'points': 10},
      ],
      'missing_sections': ['Skills'],
      'unconfirmed_count': 2,
      'progress': {'steps': ['Key roles', 'Education'], 'current': 1, 'detail': 'Role 2 of 5'},
      'resume_prompt': {
        'message': 'Welcome back',
        'options': [
          {'label': 'Continue', 'choice': 'continue', 'action': 'finish'},
        ],
      },
      'ended_session_id': 7,
    };

    test('parses the conversation, templates and panel', () {
      final r = ResumeAgentReply.fromJson(json);
      expect(r.sessionId, 's1');
      expect(r.needsStart, isTrue);
      expect(r.startOptions.single.mode, 'upload');
      expect(r.templates.map((t) => t.key), ['classic']); // the entry without a key is dropped
      expect(r.endedSessionId, '7');
      expect(r.resumePrompt!.options.single.action, 'finish');
      final panel = r.panel!;
      expect(panel.percentage, 72);
      expect(panel.percentageMissing.single.points, 10);
      expect(panel.missingSections, ['Skills']);
      expect(panel.unconfirmedCount, 2);
      expect(panel.progress!.label, 'Step 2 of 2: Education');
      expect(panel.progress!.shownDetail, 'Role 2 of 5');
    });

    test('a reply without a profile has no panel', () {
      expect(ResumeAgentReply.fromJson({'message': 'x'}).panel, isNull);
    });

    test('progress at the end says the resume is ready', () {
      final p = ResumeProgress.fromJson({'steps': ['a'], 'current': 1, 'detail': 'x'});
      expect(p.isDone, isTrue);
      expect(p.label, 'Your resume is ready');
      expect(p.shownDetail, '');
    });
  });

  group('tailor models', () {
    test('TailorView reads sections and the tailored flags', () {
      final v = TailorView.fromJson({
        'version_id': 12,
        'done': false,
        'current': 'skills',
        'target_title': 'CFO',
        'summary': 'S',
        'skills': ['A', 'B'],
        'experience': [
          {'title': 'Mgr', 'subline': 'Acme', 'bullets': ['x'], 'tailored': true, 'current': false},
        ],
        'tailored': {'about': true},
      })!;
      expect(v.versionKey, '12');
      expect(v.skills, ['A', 'B']);
      expect(v.experience.single.isTailored, isTrue);
      expect(v.isTailored('about'), isTrue);
      expect(v.isTailored('skills'), isFalse);
      expect(v.isPages, isFalse);
    });

    test('a done view with images is a set of pages', () {
      final v = TailorView.fromJson({'done': true, 'images': ['a']})!;
      expect(v.isPages, isTrue);
    });

    test('TailorReply and card helpers', () {
      final r = TailorReply.fromJson({
        'message': 'm',
        'card': {'type': 'tailor_step', 'version_id': 3},
        'view': {'version_id': 3},
      });
      expect(r.view!.versionKey, '3');
      expect(isTailorCard(r.card), isTrue);
      expect(isTailorCard({'type': 'profile_check'}), isFalse);
      expect(TailorAction.pickSkip.wire, 'pick_skip');
      expect(TailorAction.accept.wire, 'accept');
    });

    test('TailorDownload maps files', () {
      final d = TailorDownload.fromJson({
        'files': {'pdf': 'x/y.pdf'},
      });
      expect(d.files['pdf'], 'x/y.pdf');
    });
  });

  group('conversations and private details', () {
    test('ConversationMessage labels cards', () {
      final m = ConversationMessage.fromJson({
        'role': 'assistant',
        'content': 'c',
        'card': {'type': 'resume_preview', 'path': 'p.pdf'},
      });
      expect(m.isUser, isFalse);
      expect(m.cardLabel, 'Resume preview');
      expect(m.cardPath, 'p.pdf');
    });

    test('PrivateDetails text and payload', () {
      final d = PrivateDetails.fromJson({
        'notice_period': '30 days',
        'pay_min': 100,
        'pay_max': 200,
        'currency': 'USD',
        'period': 'Month',
      });
      expect(d.payText, r'$100 - $200 a Month');
      expect(d.toPayload()['pay_max'], 200);
      expect(PrivateDetails.empty.payText, '');
    });

    test('previews are keyed by template', () {
      final p = parsePreviews({
        'previews': [
          {'key': 'classic', 'image': 'data:image/png;base64,AAAA', 'pages': 2},
        ],
      });
      expect(p['classic']!.pages, 2);
      expect(dataUriBytes(p['classic']!.image), isNotNull);
      expect(dataUriBytes('http://x/y.png'), isNull);
    });
  });

  group('dates and answers', () {
    test('MonthYear.known and labels', () {
      final d = MonthYear.known('2024-09');
      expect(d.month, '8');
      expect(d.year, '2024');
      expect(d.label(const ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep']), 'Sep 2024');
      expect(d.yearMonth, '2024-09');
      expect(MonthYear.known('2024').hasDate, isFalse);
    });

    test('date range errors', () {
      final now = DateTime(2026, 6, 15);
      const start = MonthYear(month: '5', year: '2020');
      const earlier = MonthYear(month: '1', year: '2020');
      expect(dateRangeError(start, earlier, isPresent: false, now: now), 'The end date is before the start date.');
      expect(dateRangeError(start, earlier, isPresent: true, now: now), '');
      expect(
        dateRangeError(const MonthYear(month: '11', year: '2026'), MonthYear.empty, isPresent: true, now: now),
        "The start date can't be in the future.",
      );
    });

    test('pay answer and steps', () {
      expect(payAnswer('INR', 'Year', '100', '200'), 'INR 100 - 200 per Year');
      expect(payAnswer('USD', 'Month', '500', ''), 'USD 500 per Month');
      expect(payStep('INR', 'Year'), 100000);
      expect(payStep('USD', 'Month'), 500);
    });

    test('multi-select answers', () {
      expect(multiAnswer(['A', 'B'], "That's enough"), "A, B, That's enough");
      expect(multiAnswer(['A'], 'Skip'), 'Skip');
      expect(useAllValues(['Use all', 'Excel', 'Skip', 'Add another']), ['Excel']);
    });
  });

  group('profile edit', () {
    test('validation messages', () {
      expect(validateResumeEdit('experience', {'job_title': '', 'company_name': ''}).keys,
          containsAll(['job_title', 'company_name']));
      expect(
        validateResumeEdit('experience', {
          'job_title': 'a',
          'company_name': 'b',
          'start_date': '2020-05',
          'end_date': '2020-01',
        })['end_date'],
        "End date can't be before the start date",
      );
      expect(validateResumeEdit('education', {'degree_level': ''})['degree_level'], isNotNull);
      expect(
        validateResumeEdit('social_links', {
          'rows': [
            {'url': 'nope'},
          ],
        })['rows'],
        isNotNull,
      );
    });

    test('skill payload adds and removes', () {
      final p = resumeEditPayload('skill', {'skills': 'Excel, SQL'}, {
        'skills': [
          {'skill_name': 'Excel'},
          {'skill_name': 'Word'},
        ],
      });
      expect(p['data']['add'], ['Excel', 'SQL']);
      expect(p['data']['remove'], ['Word']);
    });

    test('experience payload marks a current role Present', () {
      final p = resumeEditPayload('experience', {'is_currently_working': true, 'end_date': '2021-01'}, {});
      expect(p['data']['end_date'], 'Present');
    });

    test('file names', () {
      expect(tailoredFileName('Priya_Sharma_Resume', 'Product Manager'), 'Priya_Sharma_Resume_Product_Manager');
      expect(tailoredFileName('Resume', ''), 'Resume');
    });
  });
}
