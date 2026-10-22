import 'package:flutter/material.dart';

import '../../../models/employer/applicant_job.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../professional/jobs/job_action_button.dart';
import '../../professional/jobs/job_choice_mark.dart';
import '../../professional/jobs/job_sheet_header.dart';
import '../../common/fields/bare_input_decoration.dart';

const double _kSheetHeightFactor = 0.86;
const double _kRowHeight = 56;
const double _kSearchHeight = 50;
const _kFieldRadius = BorderRadius.all(Radius.circular(8));

/// Bottom sheet to pick which job's applicants to show: search box and one
/// radio row per job post (title, posted date and status).
class RoleSheet extends StatefulWidget {
  const RoleSheet({super.key, required this.jobs, required this.selectedId});

  final List<ApplicantJob> jobs;
  final String selectedId;

  /// Resolves to the chosen job, or null when dismissed.
  static Future<ApplicantJob?> show(
    BuildContext context, {
    required List<ApplicantJob> jobs,
    required String selectedId,
  }) {
    return showModalBottomSheet<ApplicantJob>(
      context: context,
      isScrollControlled: true,
      builder: (_) => RoleSheet(jobs: jobs, selectedId: selectedId),
    );
  }

  @override
  State<RoleSheet> createState() => _RoleSheetState();
}

class _RoleSheetState extends State<RoleSheet> {
  late String _selectedId = widget.selectedId;
  String _query = '';

  List<ApplicantJob> get _matches {
    final query = _query.trim().toLowerCase();
    return query.isEmpty
        ? widget.jobs
        : widget.jobs
              .where((j) => j.title.toLowerCase().contains(query))
              .toList();
  }

  void _handleShow() {
    final job = widget.jobs.where((j) => j.id == _selectedId).firstOrNull;
    Navigator.pop(context, job);
  }

  @override
  Widget build(BuildContext context) {
    final matches = _matches;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * _kSheetHeightFactor,
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.md + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const JobSheetHeader(title: 'Choose the job role'),
              _SearchBox(onChanged: (value) => setState(() => _query = value)),
              const SizedBox(height: AppSpacing.xs),
              Flexible(
                child: matches.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: AppSpacing.lg,
                        ),
                        child: Text(
                          'No job posts match your search.',
                          style: AppText.bodyMedium,
                        ),
                      )
                    : ListView(
                        shrinkWrap: true,
                        children: [
                          for (final job in matches)
                            _RoleRow(
                              job: job,
                              isSelected: job.id == _selectedId,
                              onTap: () => setState(() => _selectedId = job.id),
                            ),
                        ],
                      ),
              ),
              const SizedBox(height: AppSpacing.sm),
              JobActionButton(
                label: 'Show applicants',
                onPressed: _selectedId.isEmpty ? null : _handleShow,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchBox extends StatelessWidget {
  const _SearchBox({required this.onChanged});

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: _kSearchHeight,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: _kFieldRadius,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(AppIcons.search, size: 22, color: AppColors.muted),
          const SizedBox(width: AppSpacing.sm - 2),
          Expanded(
            child: TextField(
              onChanged: onChanged,
              textInputAction: TextInputAction.search,
              style: AppText.bodyLarge,
              decoration: bareInputDecoration(
                hintText: 'Search your job posts',
                hintStyle: AppText.bodyLarge.copyWith(color: AppColors.faint),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleRow extends StatelessWidget {
  const _RoleRow({
    required this.job,
    required this.isSelected,
    required this.onTap,
  });

  final ApplicantJob job;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final detail = [
      job.postedLabel,
      job.statusLabel,
    ].where((part) => part.isNotEmpty).join(' · ');
    return Semantics(
      button: true,
      checked: isSelected,
      inMutuallyExclusiveGroup: true,
      label: '${job.title}, $detail',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: _kRowHeight),
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              JobChoiceMark(isRadio: true, isSelected: isSelected),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job.title,
                      style: AppText.bodyLarge.copyWith(
                        fontWeight: isSelected
                            ? FontWeight.w800
                            : FontWeight.w600,
                      ),
                    ),
                    if (detail.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(detail, style: AppText.bodySmall),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
