import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/common/layout/app_refresh.dart';
import '../../../components/employer/post_job/post_footer_bar.dart';
import '../../../components/employer/post_job/post_listing_card.dart';
import '../../../components/employer/post_job/post_listing_message.dart';
import '../../../components/employer/post_job/post_listing_skeleton.dart';
import '../../../components/employer/post_job/post_listing_sort_sheet.dart';
import '../../../components/employer/post_job/post_listing_toolbar.dart';
import '../../../components/employer/post_job/post_page_title.dart';
import '../../../components/employer/post_job/post_save_status.dart';
import '../../../components/employer/post_job/post_status_filter_row.dart';
import '../../../components/employer/post_job/post_step_header.dart';
import '../../../models/employer/job_modes.dart';
import '../../../models/employer/post_job_listing.dart';
import '../../../public/app_icons.dart';
import '../../../store/employer/post_job_store.dart';
import '../../../store/employer/post_listings_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../utils/toast.dart';
import 'post_delete_draft_dialog.dart';

/// "Continue a draft" and "Pick a past job" (boards App-Emp-PostDraftList and
/// App-Emp-PostTemplate): one searchable, selectable list of saved posts. The
/// chosen one fills the wizard, which this page then reveals again.
class PostListingScreen extends StatefulWidget {
  const PostListingScreen({super.key, required this.kind});

  final ListingKind kind;

  @override
  State<PostListingScreen> createState() => _PostListingScreenState();
}

class _PostListingScreenState extends State<PostListingScreen> {
  bool get _isDraft => widget.kind == ListingKind.drafts;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_load()));
  }

  Future<void> _load() async {
    if (!mounted) return;
    final store = context.read<PostListingsStore>()..resetView();
    await store.load(widget.kind, force: true);
    if (!mounted || store.selectedId != null) return;
    final first = store.visible(widget.kind);
    if (first.isNotEmpty) store.select(first.first.id);
  }

  void _handleUse(PostJobListing listing) {
    context.read<PostJobStore>().useListing(
      listing,
      _isDraft ? PostMode.draft : PostMode.template,
    );
    Navigator.pop(context);
  }

  void _handleClose() {
    final navigator = Navigator.of(context);
    navigator
      ..pop()
      ..pop();
  }

  Future<void> _handleSort(PostListingsStore store) async {
    final sort = await showPostListingSortSheet(context, current: store.sort);
    if (sort != null) store.setSort(sort);
  }

  Future<void> _handleDelete(
    PostListingsStore store,
    PostJobListing draft,
  ) async {
    final confirmed = await confirmDeleteDraft(context, draft.title);
    if (!confirmed || !mounted) return;
    final error = await store.deleteDraft(draft.id);
    if (error != null && mounted) showToast(context, error);
  }

  Widget _list(PostListingsStore store) {
    final kind = widget.kind;
    if (store.isLoading(kind) && !store.hasLoaded(kind)) {
      return const PostListingSkeleton();
    }
    final error = store.errorOf(kind);
    if (error != null && store.all(kind).isEmpty) {
      return PostListingMessage(
        icon: AppIcons.wifiOff,
        title: 'Could not load your posts',
        message: error,
        actionLabel: 'Try again',
        onAction: _load,
      );
    }
    final items = store.visible(kind);
    if (items.isEmpty) {
      final hasAny = store.all(kind).isNotEmpty;
      return PostListingMessage(
        icon: hasAny ? AppIcons.searchOff : AppIcons.postDraft,
        title: hasAny
            ? 'No matches'
            : (_isDraft ? 'No draft job post' : 'No job template'),
        message: hasAny
            ? 'Try another title or filter.'
            : (_isDraft
                  ? 'Posts you start and leave unfinished appear here.'
                  : 'Jobs you have posted appear here to copy from.'),
      );
    }
    return Padding(
      padding: AppSpacing.screenPadding,
      child: Column(
        children: [
          for (final item in items) ...[
            PostListingCard(
              listing: item,
              kind: kind,
              isSelected: store.selectedId == item.id,
              onTap: () => store.select(item.id),
              onDelete: _isDraft ? () => _handleDelete(store, item) : null,
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          if (_isDraft) const _AutosaveNote(),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<PostListingsStore>();
    final kind = widget.kind;
    final selected = store.selected;
    final count = store.visible(kind).length;
    final noun = _isDraft
        ? (count == 1 ? 'draft' : 'drafts')
        : (count == 1 ? 'posted job' : 'posted jobs');
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          PostStepHeader(
            step: 1,
            title: _isDraft ? 'Use draft' : 'Choose a template',
            onBack: () => Navigator.pop(context),
            onClose: _handleClose,
          ),
          Expanded(
            child: AppRefresh(
              onRefresh: () => store.load(kind, force: true),
              failure: () => store.errorOf(kind),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                children: [
                  PostPageTitle(
                    title: _isDraft ? 'Continue a draft' : 'Pick a past job',
                    subtitle: _isDraft
                        ? 'Pick up a post you started and did not finish.'
                        : 'We will copy its details into a new post. You can edit everything before it goes live.',
                  ),
                  PostListingToolbar(
                    hint: _isDraft ? 'Search drafts' : 'Search by job title',
                    onQueryChanged: store.setQuery,
                    onSort: () => _handleSort(store),
                  ),
                  if (!_isDraft && store.all(kind).isNotEmpty) ...[
                    const SizedBox(height: 14),
                    PostStatusFilterRow(
                      statuses: store.statuses(kind),
                      selected: store.status,
                      totalCount: store.all(kind).length,
                      onSelected: store.setStatus,
                    ),
                  ],
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.gutter,
                      18,
                      AppSpacing.gutter,
                      10,
                    ),
                    child: Text(
                      '$count $noun',
                      style: AppText.bodyLarge.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.heading,
                      ),
                    ),
                  ),
                  _list(store),
                ],
              ),
            ),
          ),
          PostFooterBar(
            status: PostStatusLine(
              icon: AppIcons.info,
              text: _isDraft
                  ? 'You will return to the step you stopped at'
                  : 'Applicants and answers are not copied',
            ),
            primaryLabel: _isDraft ? 'Continue draft' : 'Use this template',
            onPrimary: selected == null ? null : () => _handleUse(selected),
          ),
        ],
      ),
    );
  }
}

class _AutosaveNote extends StatelessWidget {
  const _AutosaveNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.primaryTint,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(
            AppIcons.infoFilled,
            size: 18,
            color: AppColors.primaryDark,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Drafts are saved automatically while you post a job.',
              style: AppText.bodySmall.copyWith(
                fontSize: 12,
                color: AppColors.primaryDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
