import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/services/professional/apply_form.dart';
import 'package:second_careers/validate/professional/job_validators.dart';

void main() {
  group('validateApplyJob', () {
    Map<String, String> run({
      bool requiresResume = false,
      String existing = '',
      bool useExisting = true,
      bool hasFile = false,
      bool requiresCover = false,
      bool hasCover = false,
    }) =>
        validateApplyJob(
          jobId: 5,
          requiresResume: requiresResume,
          existingResume: existing,
          answers: const [],
          useExistingResume: useExisting,
          hasResumeFile: hasFile,
          requiresCoverLetter: requiresCover,
          hasCoverLetter: hasCover,
        );

    test('needs nothing when nothing is required', () => expect(run(), isEmpty));
    test('saved resume satisfies a required resume', () => expect(run(requiresResume: true, existing: 'cv.pdf'), isEmpty));
    test('a new file satisfies it when not using the saved one', () {
      expect(run(requiresResume: true, useExisting: false, hasFile: true), isEmpty);
    });
    test('a missing new file is an error', () => expect(run(requiresResume: true, useExisting: false), contains('resume')));
    test('no saved resume is an error', () => expect(run(requiresResume: true), contains('user_resume')));
    test('a required cover letter needs a file', () {
      expect(run(requiresCover: true), contains('cover_letter_file'));
      expect(run(requiresCover: true, hasCover: true), isEmpty);
    });
  });

  group('applyFormFields', () {
    const answers = [(questionId: '7', answer: 'Yes')];

    test('sends the saved resume name and the question list', () {
      final fields = applyFormFields(
        jobId: 3,
        answers: answers,
        requiresResume: true,
        requiresCoverLetter: false,
        resumeName: 'cv.pdf',
      );
      expect(fields['resume'], 'null');
      expect(fields['resume_name'], 'cv.pdf');
      expect(fields['status_questions_list'], '1');
      expect(fields['questions_list[0][question_id]'], '7');
      expect(fields['questions_list[0][answer]'], 'Yes');
      expect(fields['job_id'], '3');
    });

    test('uses the picked file name and leaves the file part to the caller', () {
      final fields = applyFormFields(
        jobId: 3,
        answers: const [],
        requiresResume: true,
        requiresCoverLetter: true,
        resumeFileName: 'new.pdf',
        hasCoverLetterFile: true,
      );
      expect(fields['resume_name'], 'new.pdf');
      expect(fields.containsKey('resume'), isFalse);
      expect(fields.containsKey('cover_letter'), isFalse);
      expect(fields['status_questions_list'], 'null');
    });

    test('adds nothing for documents the job does not ask for', () {
      final fields = applyFormFields(jobId: 1, answers: const [], requiresResume: false, requiresCoverLetter: false);
      expect(fields.keys, unorderedEquals(['status_questions_list', 'job_id']));
    });
  });
}
