import 'package:flutter/material.dart';

import '../../../components/employer/post_job/post_basics_form.dart';
import '../../../components/employer/post_job/post_questions_form.dart';
import '../../../components/employer/post_job/post_save_status.dart';
import '../../../components/employer/post_job/post_skills_form.dart';
import '../../../components/employer/post_job/post_step_header.dart';
import '../../../components/employer/post_job/review/post_review_card.dart';
import '../../../models/employer/job_modes.dart';
import '../../../public/app_icons.dart';
import '../../../store/employer/post_job_store.dart';
import '../../../validate/employer/create_job_validator.dart';
import 'post_form_page.dart';
import 'post_how_body.dart';

/// Builds the wizard page of the store's current stage: its title, body,
/// status line and footer button. The screen supplies what the buttons do.
class PostStageView extends StatelessWidget {
  const PostStageView({
    super.key,
    required this.store,
    required this.scrollController,
    required this.onStart,
    required this.onNext,
    required this.onPublish,
    required this.onBack,
    required this.onClose,
  });

  final PostJobStore store;
  final ScrollController scrollController;
  final VoidCallback onStart;
  final VoidCallback onNext;
  final VoidCallback onPublish;
  final VoidCallback onBack;
  final VoidCallback onClose;

  Widget? _status() {
    switch (store.stage) {
      case PostStage.how:
        return const PostStatusLine(
          icon: AppIcons.postCloudSync,
          text: 'Your progress saves automatically as a draft',
        );
      case PostStage.review:
        final complete = validateCreateJob(
          store.form,
          PostStage.review,
        ).isEmpty;
        return PostStatusLine(
          icon: complete ? AppIcons.checkCircle : AppIcons.info,
          text: complete
              ? 'All required fields complete'
              : 'Some required fields are missing',
        );
      case PostStage.basics || PostStage.skills || PostStage.questions:
        if (store.saveState == SaveState.saving) {
          return const PostStatusLine(
            icon: AppIcons.postSyncing,
            text: 'Saving…',
            isBusy: true,
          );
        }
        if (!store.autoSaves) return null;
        if (store.saveState == SaveState.saved) {
          return PostStatusLine(
            icon: AppIcons.postCloudDone,
            text: savedLabel(store.savedAt),
          );
        }
        return const PostStatusLine(
          icon: AppIcons.postCloudSync,
          text: 'Your progress saves automatically as a draft',
        );
    }
  }

  Widget _body() => switch (store.stage) {
    PostStage.how => PostHowBody(
      options: store.json!.postOptions,
      selected: store.mode,
      onSelected: store.setMode,
    ),
    PostStage.basics => PostBasicsForm(store: store),
    PostStage.skills => PostSkillsForm(store: store),
    PostStage.questions => PostQuestionsForm(store: store),
    PostStage.review => PostReviewCard(
      form: store.form,
      companyName: store.access.companyName,
      onEdit: store.editSection,
    ),
  };

  String _primaryLabel() => switch (store.stage) {
    PostStage.how => store.mode == PostMode.newJob ? 'Create job' : 'Continue',
    PostStage.questions => 'Review',
    PostStage.review => store.isEdit ? 'Update job' : 'Publish job',
    _ => 'Next',
  };

  @override
  Widget build(BuildContext context) {
    final stage = store.stage;
    final info = store.json!.steps[stage.index];
    final canGoBack = stage != PostStage.how;
    final isEdit = store.isEdit;
    return PostFormPage(
      key: ValueKey(stage),
      step: isEdit ? stage.index : stage.index + 1,
      totalSteps: isEdit ? kPostTotalSteps - 1 : kPostTotalSteps,
      stepTitle: info.title,
      title: stage == PostStage.how
          ? 'How would you like to post your job?'
          : info.title,
      subtitle: stage == PostStage.how
          ? 'Pick a starting point. You can change everything before it goes live.'
          : info.subtitle,
      body: _body(),
      status: _status(),
      errorCount: store.errorCount,
      scrollController: scrollController,
      primaryLabel: _primaryLabel(),
      isLoading: store.saveState == SaveState.saving,
      onPrimary: switch (stage) {
        PostStage.how => onStart,
        PostStage.review => onPublish,
        _ => onNext,
      },
      onBack: canGoBack ? onBack : null,
      onClose: onClose,
    );
  }
}
