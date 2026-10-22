import 'package:flutter/material.dart';

import '../../common/fields/field_requirement.dart';
import '../../../store/employer/post_job_store.dart';
import '../../../stylesheet/app_spacing.dart';
import 'post_extra_questions_card.dart';
import 'post_yes_no_card.dart';

/// Step 4 of the wizard: what applicants must send, email notifications and
/// the extra questions (board App-Emp-PostStep4).
class PostQuestionsForm extends StatelessWidget {
  const PostQuestionsForm({super.key, required this.store});

  final PostJobStore store;

  @override
  Widget build(BuildContext context) {
    final form = store.form;
    final errors = store.errors;
    final yesNo = store.json!.yesNo;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PostYesNoCard(
          heading: 'Questions',
          options: yesNo,
          questions: [
            PostYesNoQuestion(
              requirement: FieldRequirement.required,
              title: 'Do you want the professional to upload the resume?',
              value: form.requiredResume,
              errorText: errors['required_resume'],
              onChanged: (v) => store.edit((f) => f.requiredResume = v),
            ),
            PostYesNoQuestion(
              requirement: FieldRequirement.required,
              title: 'Do you want the professional to upload the cover letter?',
              value: form.requiredCoverLetter,
              errorText: errors['required_cover_letter'],
              onChanged: (v) => store.edit((f) => f.requiredCoverLetter = v),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        PostYesNoCard(
          heading: 'Notifications',
          options: yesNo,
          questions: [
            PostYesNoQuestion(
              requirement: FieldRequirement.required,
              title: 'Send an email notification for each new application',
              value: form.receiveNotification,
              errorText: errors['receive_notification'],
              onChanged: (v) => store.edit((f) => f.receiveNotification = v),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        PostExtraQuestionsCard(
          questions: form.preScreenQues,
          onAdd: (q) =>
              store.edit((f) => f.preScreenQues = [...f.preScreenQues, q]),
          onRemove: (i) => store.edit(
            (f) => f.preScreenQues = [...f.preScreenQues]..removeAt(i),
          ),
        ),
      ],
    );
  }
}
