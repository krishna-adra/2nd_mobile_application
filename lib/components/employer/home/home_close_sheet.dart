import 'package:flutter/material.dart';

import '../../../json/common/auth_json.dart';
import '../../../models/employer/home_close_candidate.dart';
import '../../../models/employer/home_job.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../utils/toast.dart';
import '../../../validate/common/validators.dart';
import '../../../validate/employer/home_validators.dart';
import '../../common/fields/multi_select_field.dart';
import '../common/employer_footer_buttons.dart';
import '../common/employer_sheet.dart';
import '../../common/fields/field_label.dart';
import '../../common/fields/field_requirement.dart';
import 'home_choice_row.dart';
import 'home_feedback_field.dart';

const String _kYes = 'Yes';
const String _kNo = 'No';
const String _kQuestion =
    'Were you able to fill this role through 2nd Careers?';
const String _kFeedbackLabel =
    'Kindly provide your feedback regarding posting this job through 2nd Careers';

/// What the employer answers when closing a job.
typedef HomeCloseAnswer = ({
  bool isRoleFilled,
  List<String> candidateIds,
  String feedback,
});

/// Closing a job asks whether the role was filled, who was hired and for
/// feedback (web: the `home_close_modal`). [loadCandidates] lists the people
/// who applied; [onSubmit] closes the job and returns an error message, or
/// null when it worked, which closes the sheet.
class HomeCloseSheet extends StatefulWidget {
  const HomeCloseSheet({
    super.key,
    required this.job,
    required this.loadCandidates,
    required this.onSubmit,
  });

  final HomeJob job;
  final Future<List<HomeCloseCandidate>> Function() loadCandidates;
  final Future<String?> Function(HomeCloseAnswer answer) onSubmit;

  static Future<bool?> show(
    BuildContext context, {
    required HomeJob job,
    required Future<List<HomeCloseCandidate>> Function() loadCandidates,
    required Future<String?> Function(HomeCloseAnswer) onSubmit,
  }) {
    return EmployerSheet.show<bool>(
      context,
      builder: (_) => HomeCloseSheet(
        job: job,
        loadCandidates: loadCandidates,
        onSubmit: onSubmit,
      ),
    );
  }

  @override
  State<HomeCloseSheet> createState() => _HomeCloseSheetState();
}

class _HomeCloseSheetState extends State<HomeCloseSheet> {
  final TextEditingController _feedback = TextEditingController();
  List<HomeCloseCandidate> _candidates = const [];
  List<Option> _hired = const [];
  bool _isFilled = true;
  bool _submitting = false;
  FormErrors _errors = const {};

  List<Option> get _options => [
    for (final (index, c) in _candidates.indexed) Option(index, c.name),
  ];

  @override
  void initState() {
    super.initState();
    _loadCandidates();
  }

  @override
  void dispose() {
    _feedback.dispose();
    super.dispose();
  }

  Future<void> _loadCandidates() async {
    try {
      final candidates = await widget.loadCandidates();
      if (mounted) setState(() => _candidates = candidates);
    } on Exception catch (e) {
      if (mounted) showToast(context, '$e');
    }
  }

  Future<void> _handleSubmit() async {
    final ids = [for (final option in _hired) _candidates[option.value].id];
    final errors = validateCloseJob(
      jobId: widget.job.id,
      isRoleFilled: _isFilled ? 'Y' : 'N',
      candidateIds: _isFilled ? ids : const [],
      feedback: _feedback.text,
    );
    setState(() => _errors = errors);
    if (errors.isNotEmpty) return;
    setState(() => _submitting = true);
    final error = await widget.onSubmit((
      isRoleFilled: _isFilled,
      candidateIds: _isFilled ? ids : const [],
      feedback: _feedback.text.trim(),
    ));
    if (!mounted) return;
    if (error == null) return Navigator.pop(context, true);
    setState(() => _submitting = false);
    showToast(context, error);
  }

  @override
  Widget build(BuildContext context) {
    return EmployerSheet(
      title: 'Close job',
      subtitle: widget.job.title,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(
                top: AppSpacing.xs,
                bottom: AppSpacing.xxs,
              ),
              child: FieldLabel(
                label: _kQuestion,
                requirement: FieldRequirement.required,
                style: AppText.bodyLarge.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            HomeChoiceRow(
              label: _kYes,
              isSelected: _isFilled,
              onTap: () => setState(() => _isFilled = true),
            ),
            HomeChoiceRow(
              label: _kNo,
              isSelected: !_isFilled,
              hasDivider: false,
              onTap: () => setState(() => _isFilled = false),
            ),
            if (_isFilled) ...[
              const SizedBox(height: AppSpacing.sm),
              MultiSelectField(
                label: 'Hired candidate',
                requirement: FieldRequirement.required,
                hint: 'Select the hired candidate',
                options: _options,
                selected: _hired,
                errorText: _errors['candidates'],
                onChanged: (value) => setState(() => _hired = value),
              ),
            ],
            if (_errors['role'] != null)
              Text(
                _errors['role']!,
                style: AppText.bodySmall.copyWith(color: AppColors.error),
              ),
            const SizedBox(height: AppSpacing.md),
            HomeFeedbackField(
              controller: _feedback,
              label: _kFeedbackLabel,
              requirement: FieldRequirement.required,
              hint: 'Enter your feedback here...',
              errorText: _errors['feedback'],
            ),
            const SizedBox(height: AppSpacing.md),
            EmployerFooterButtons(
              primaryLabel: 'Close job',
              isLoading: _submitting,
              onPrimary: _handleSubmit,
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }
}
