import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/models/professional/resume_builder/resume_agent_reply.dart';
import 'package:second_careers/models/professional/resume_builder/resume_chat_state.dart';
import 'package:second_careers/models/professional/resume_builder/tailor_models.dart';
import 'package:second_careers/store/professional/resume_tailor_actions.dart';

ResumeAgentReply _reply(Map<String, dynamic> json) => ResumeAgentReply.fromJson(json);

void main() {
  group('chat state transitions', () {
    test('a step shows the user bubble and a loader, then Navi replies', () {
      var s = const ResumeChatState();
      s = s.requested(userBubble: [const ResumeChatMessage.user('Hello')]);
      expect(s.chatbotLoading, isTrue);
      expect(s.messages.map((m) => m.isLoader), [false, true]);

      s = s.succeeded(
        _reply({
          'session_id': 'a',
          'message': 'Hi there',
          'input': {'type': 'choices', 'options': ['Yes', 'No']},
        }),
      );
      s = s.finished(isSuccess: true);
      expect(s.chatbotLoading, isFalse);
      expect(s.messages.map((m) => m.text), ['Hello', 'Hi there']);
      expect(s.messages.last.options, ['Yes', 'No']);
      expect(s.messages.last.multiple, isFalse);
      expect(s.sessionId, 'a');
    });

    test('init restores the whole conversation and the panel', () {
      final s = const ResumeChatState().succeeded(
        _reply({
          'needs_start': false,
          'messages': [
            {'role': 'assistant', 'content': 'Welcome'},
            {'role': 'user', 'content': 'Hi'},
            {
              'role': 'assistant',
              'content': 'Dates?',
              'input': {'type': 'date_range'},
            },
          ],
          'profile': {'first_name': 'A'},
          'profile_percentage': 40,
          'progress': {'steps': ['x', 'y'], 'current': 0, 'detail': ''},
        }),
        isReset: true,
      );
      expect(s.messages, hasLength(3));
      expect(s.messages[1].fromUser, isTrue);
      expect(s.pendingInput?['type'], 'date_range');
      expect(s.profilePercentage, 40);
      expect(s.hasStarted, isTrue);
      expect(s.panelMode, ResumePanelMode.profile);
      expect(s.tailorView, isNull);
    });

    test('init keeps the chat on screen while it loads', () {
      final s = const ResumeChatState(messages: [ResumeChatMessage(text: 'old')])
          .requested(isReset: true);
      expect(s.messages.map((m) => m.text), ['old']);
    });

    test('a failed step takes back the pending input and drops the loader', () {
      var s = const ResumeChatState(pendingInput: {'type': 'month_year'});
      s = s.requested(userBubble: [const ResumeChatMessage.user('Jul 2015')]);
      expect(s.pendingInput, isNull);
      s = s.finished(isSuccess: false);
      expect(s.pendingInput?['type'], 'month_year');
      expect(s.messages.where((m) => m.isLoader), isEmpty);
      expect(s.chatbotLoading, isFalse);
    });

    test('a failed start removes the user bubble', () {
      var s = const ResumeChatState().requested(userBubble: [const ResumeChatMessage.user('Uploaded cv.pdf')]);
      s = s.finished(isSuccess: false, flag: 'start', hasUserBubble: true);
      expect(s.messages, isEmpty);
    });

    test('a reply with a card keeps it, and the progress bar carries over', () {
      var s = const ResumeChatState(progress: ResumeProgress(steps: ['a'], current: 0, detail: ''));
      s = s.succeeded(
        _reply({
          'message': 'Check',
          'input': {'type': 'profile_check', 'items': [], 'options': ['Update now', 'Later']},
          'profile': {'first_name': 'A'},
        }),
      );
      expect(s.messages.last.cardType, 'profile_check');
      expect(s.messages.last.options, ['Update now', 'Later']);
      expect(s.progress, isNotNull); // kept: the reply had none
    });

    test('multi_choices stay as the answer widget and as multiple options', () {
      final s = const ResumeChatState().succeeded(
        _reply({'message': 'Pick', 'input': {'type': 'multi_choices', 'options': ['A', 'B']}}),
      );
      expect(s.messages.last.multiple, isTrue);
      expect(s.pendingInput?['type'], 'multi_choices');
    });

    test('completed adds the ready message only when done', () {
      const base = ResumeChatState();
      expect(base.completed(status: 'needs_confirmation'), same(base));
      final done = base.completed(status: 'done', data: {
        'message': 'Your resume is ready',
        'generated_resume': 'p.pdf',
        'separate_resume': true,
      });
      expect(done.messages.single.text, 'Your resume is ready');
      expect(done.generatedResume, 'p.pdf');
      expect(done.separateResume, isTrue);
    });
  });

  group('derived step state', () {
    test('latest indexes and isCustomising', () {
      const s = ResumeChatState(
        messages: [
          ResumeChatMessage(text: 'a'),
          ResumeChatMessage.user('b'),
          ResumeChatMessage(text: 'c', card: {'type': 'tailor_step', 'stage': 'about'}),
          ResumeChatMessage(text: 'd', card: {'type': 'resume_preview'}),
        ],
      );
      expect(s.latestNavi, 3);
      expect(s.latestTailor, 2);
      expect(s.latestPreview, 3);
      expect(s.isCustomising, isTrue);
    });

    test('a finished customised resume is not customising', () {
      const s = ResumeChatState(messages: [ResumeChatMessage(card: {'type': 'tailored_resume'})]);
      expect(s.isCustomising, isFalse);
      const done = ResumeChatState(messages: [ResumeChatMessage(card: {'type': 'tailor_step', 'stage': 'done'})]);
      expect(done.isCustomising, isFalse);
    });

    test('options are enabled only when Navi is idle and no welcome-back prompt', () {
      const withOptions = ResumeChatState(messages: [ResumeChatMessage(options: ['x'])]);
      expect(withOptions.hasOptions(), isTrue);
      expect(withOptions.copyWith(chatbotLoading: true).hasOptions(), isFalse);
      expect(
        withOptions.copyWith(resumePrompt: const ResumePrompt(message: 'm', options: [])).hasOptions(),
        isFalse,
      );
      const start = ResumeChatState(needsStart: true);
      expect(start.hasOptions(), isTrue);
      expect(start.hasOptions(pasteOpen: true), isFalse);
    });

    test('loader text goes on the loader only', () {
      var s = const ResumeChatState().requested();
      s = s.withLoaderText('Navi is thinking…');
      expect(s.messages.last.loaderText, 'Navi is thinking…');
      expect(const ResumeChatState(messages: [ResumeChatMessage(text: 'x')]).withLoaderText('t').messages.single.loaderText, isNull);
    });
  });

  group('customise chat', () {
    test('a reply with a view shows the customised panel', () {
      var s = const ResumeChatState().tailorRequested(displayMessage: 'Use this');
      expect(s.chatbotLoading, isTrue);
      expect(s.messages.map((m) => m.fromUser), [true, false]);
      s = s.tailorFinished(
        TailorReply.fromJson({
          'message': 'Next',
          'card': {'type': 'tailor_step'},
          'view': {'version_id': 5},
        }),
      );
      expect(s.chatbotLoading, isFalse);
      expect(s.messages.last.cardType, 'tailor_step');
      expect(s.tailorView!.versionKey, '5');
      expect(s.isTailoredPanel, isTrue);
    });

    test('a failed step takes the user bubble back', () {
      final s = const ResumeChatState().tailorRequested(displayMessage: 'Use this').tailorFinished(null);
      expect(s.messages, isEmpty);
      expect(s.chatbotLoading, isFalse);
    });

    test('bubbles for step, missing and target answers', () {
      expect(stepDisplayMessage(TailorAction.accept, selected: ['A', 'B']), 'Use these skills: A, B');
      expect(stepDisplayMessage(TailorAction.accept), 'Use this');
      expect(stepDisplayMessage(TailorAction.keep), 'Keep original');
      expect(stepDisplayMessage(TailorAction.change, feedback: 'shorter'), 'Change: shorter');
      expect(stepDisplayMessage(TailorAction.pickSkip), 'Skip');
      expect(missingDisplayMessage({'step': 'confirm'}, ''), 'Confirm & Update');
      expect(missingDisplayMessage({'step': 'details', 'text': 'abc'}, ''), 'abc');
      expect(targetDisplayMessage({'kind': 'mismatch_no'}, ''), 'No, use another job');
      expect(targetDisplayMessage({'kind': 'job'}, 'CFO'), 'CFO');
      expect(targetDisplayMessage({'kind': 'jd'}, ''), 'Pasted a job description');
    });
  });
}
