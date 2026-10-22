import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/common/layout/app_refresh.dart';
import '../../../components/employer/pool/pool_error_view.dart';
import '../../../components/professional/profile/page_header.dart';
import '../../../components/employer/pool/pool_profile_body.dart';
import '../../../components/employer/pool/pool_profile_skeleton.dart';
import '../../../models/employer/pool_professional.dart';
import '../../../public/app_icons.dart';
import '../../../store/employer/pool_candidate_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../common/offline/network_error.dart';
import '../../../components/professional/jobs/job_action_button.dart';
import 'pool_actions.dart';

const double _kInviteHeight = 60;

/// Full profile of one pool professional (board App-Emp-PoolProfile), opened
/// from "View profile". Shows the list summary at once and the other sections
/// when `/on_click_load_more` answers.
class EmployerPoolProfileScreen extends StatefulWidget {
  const EmployerPoolProfileScreen({super.key, required this.summary});

  final PoolProfessional summary;

  @override
  State<EmployerPoolProfileScreen> createState() =>
      _EmployerPoolProfileScreenState();
}

class _EmployerPoolProfileScreenState extends State<EmployerPoolProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(context.read<PoolCandidateStore>().open(widget.summary));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<PoolCandidateStore>();
    final current = store.professional;
    final professional =
        current != null &&
            current.professionalId == widget.summary.professionalId
        ? current
        : widget.summary;
    final failed = store.error != null || store.isOffline;
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          PageHeader(
            title: 'Full profile',
            actions: [
              IconButton(
                tooltip: 'Share profile ${professional.professionalId}',
                onPressed: () => PoolActions.share(context, professional),
                icon: const Icon(
                  AppIcons.iosShare,
                  color: AppColors.primaryDark,
                ),
              ),
            ],
          ),
          Expanded(
            child: AppRefresh(
              onRefresh: () => store.refresh(widget.summary),
              failure: () => store.refreshError,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.gutter),
                children: [
                  PoolProfileBody(professional: professional),
                  if (store.isLoading) ...[
                    const SizedBox(height: AppSpacing.sm),
                    const PoolProfileSkeleton(),
                  ],
                  if (failed)
                    PoolErrorView(
                      title: 'Could not load this profile',
                      message: store.error ?? kOfflineMessage,
                      onRetry: () => unawaited(store.open(widget.summary)),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.white,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              14,
              AppSpacing.gutter,
              AppSpacing.sm,
            ),
            child: SizedBox(
              width: double.infinity,
              child: JobActionButton(
                label: 'Invite to apply',
                height: _kInviteHeight,
                onPressed: () => PoolActions.invite(context, professional),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
