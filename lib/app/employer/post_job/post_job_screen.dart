import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/employer/post_job/post_draft_sheet.dart';
import '../../../components/employer/post_job/post_form_skeleton.dart';
import '../../../components/employer/post_job/post_listing_message.dart';
import '../../../components/employer/post_job/post_publishing_view.dart';
import '../../../components/employer/post_job/post_step_header.dart';
import '../../../components/employer/post_job/post_success_view.dart';
import '../../../models/employer/job_form.dart';
import '../../../models/employer/job_modes.dart';
import '../../../public/app_icons.dart';
import '../../../store/employer/employer_nav_store.dart';
import '../../../store/employer/post_job_store.dart';
import '../../../store/employer/post_listings_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../utils/toast.dart';
import '../employer_routes.dart';
import 'employer_post_job_routes.dart';
import 'post_discard_changes_dialog.dart';
import 'post_stage_view.dart';

/// The post-a-job wizard (web: `employer/home/multistepform`): start page,
/// three form pages, review, publishing and the success page. Pass
/// [editJobId] to edit a posted job, which opens on its first form page with Previous / Next like the web.
class PostJobScreen extends StatefulWidget {
  const PostJobScreen({super.key, this.editJobId});

  final String? editJobId;

  @override
  State<PostJobScreen> createState() => _PostJobScreenState();
}

class _PostJobScreenState extends State<PostJobScreen> {
  final ScrollController _scroll = ScrollController();
  late final PostJobStore _store = context.read<PostJobStore>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_open()));
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    await _store.start(editJobId: widget.editJobId);
    if (!mounted || widget.editJobId != null || _store.loadError != null) {
      return;
    }
    if (_store.access.hasReachedLimit) {
      showToast(context, 'You have reached the job post limit of your plan.');
      Navigator.pop(context);
      return;
    }
    await _offerDrafts();
  }

  /// Offers to carry on with an unfinished post when the start page opens.
  Future<void> _offerDrafts() async {
    final listings = context.read<PostListingsStore>();
    await listings.load(ListingKind.drafts, force: true);
    final drafts = listings.all(ListingKind.drafts);
    if (!mounted || drafts.isEmpty || _store.stage != PostStage.how) return;
    final chosen = await showPostDraftSheet(context, drafts);
    if (chosen != null) _store.useListing(chosen, PostMode.draft);
  }

  void _scrollToTop() {
    if (_scroll.hasClients) {
      unawaited(
        _scroll.animateTo(
          0,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        ),
      );
    }
  }

  Future<void> _handleStart() async {
    switch (_store.mode) {
      case PostMode.newJob:
        _store.startBlank();
      case PostMode.template:
        await Navigator.pushNamed(context, PostJobRoutes.templates);
      case PostMode.draft:
        await Navigator.pushNamed(context, PostJobRoutes.drafts);
    }
  }

  Future<void> _handleNext() async {
    final moved = await _store.next();
    if (!moved) _scrollToTop();
  }

  Future<void> _handlePublish() async {
    final done = await _store.publish();
    if (!done) _scrollToTop();
  }

  /// Closes the wizard; an edit with unsaved changes asks first.
  Future<void> _handleClose() async {
    if (_store.hasUnsavedChanges && !await confirmDiscardJobChanges(context)) {
      return;
    }
    if (mounted) Navigator.pop(context);
  }

  void _handleBack() {
    if (!_store.back()) unawaited(_handleClose());
  }

  void _goHome({EmployerTab? tab}) {
    if (tab != null) context.read<EmployerNavStore>().select(tab);
    Navigator.popUntil(
      context,
      (route) => route.settings.name == EmployerRoutes.home || route.isFirst,
    );
  }

  void _showQueuedMessage() {
    final message = _store.takeMessage();
    if (message != null) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => mounted ? showToast(context, message) : null,
      );
    }
  }

  Widget _closeOnlyBar() {
    final isEdit = widget.editJobId != null;
    return PostStepHeader(
      step: 1,
      title: isEdit ? 'Job basics' : 'How to post',
      totalSteps: isEdit ? kPostTotalSteps - 1 : kPostTotalSteps,
      onClose: () => Navigator.pop(context),
    );
  }

  Widget _content(PostJobStore store) {
    final json = store.json;
    if (store.loadError != null) {
      return Column(
        children: [
          _closeOnlyBar(),
          Expanded(
            child: Center(
              child: PostListingMessage(
                icon: AppIcons.wifiOff,
                title: 'Could not open the job form',
                message: store.loadError!,
                actionLabel: 'Try again',
                onAction: () => unawaited(_open()),
              ),
            ),
          ),
        ],
      );
    }
    if (store.isLoading || json == null) {
      return Column(
        children: [
          _closeOnlyBar(),
          const Expanded(
            child: SingleChildScrollView(
              physics: NeverScrollableScrollPhysics(),
              child: PostFormSkeleton(),
            ),
          ),
        ],
      );
    }
    final form = store.form;
    final result = store.result;
    if (result != null) {
      return SafeArea(
        child: PostSuccessView(
          title: form.jobTitle,
          isUpdate: store.isEdit,
          hasNotifications: form.receiveNotification == kYesLabel,
          shareLink: result.shareUrl,
          onViewApplicants: () => _goHome(tab: EmployerTab.applicants),
          onPostAnother: () => unawaited(store.start()),
          onHome: _goHome,
        ),
      );
    }
    if (store.isPublishing) {
      final company = store.access.companyName;
      return PostPublishingView(
        subtitle: [
          form.jobTitle,
          company,
        ].where((p) => p.isNotEmpty).join(' · '),
        isUpdate: store.isEdit,
        hasDraft: store.autoSaves,
      );
    }
    return PostStageView(
      store: store,
      scrollController: _scroll,
      onStart: () => unawaited(_handleStart()),
      onNext: () => unawaited(_handleNext()),
      onPublish: () => unawaited(_handlePublish()),
      onBack: _handleBack,
      onClose: () => unawaited(_handleClose()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<PostJobStore>();
    _showQueuedMessage();
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBack();
      },
      child: Scaffold(backgroundColor: AppColors.bg, body: _content(store)),
    );
  }
}
