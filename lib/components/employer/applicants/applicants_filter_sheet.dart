import 'package:flutter/material.dart';

import '../../../json/professional/profile_json.dart';
import '../../../models/employer/applicant_filters.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../utils/toast.dart';
import '../../../validate/employer/applicants_validators.dart';
import '../../professional/jobs/job_action_button.dart';
import '../../professional/jobs/job_option_picker_sheet.dart';
import '../../professional/jobs/job_sheet_header.dart';
import 'filter_chips_field.dart';
import 'filter_city_field.dart';

const double _kSheetHeightFactor = 0.9;

/// Bottom sheet to narrow an applicants list by skills and cities. Pops with
/// the filters to apply; an empty [ApplicantFilters] means "clear".
class ApplicantsFilterSheet extends StatefulWidget {
  const ApplicantsFilterSheet({super.key, required this.initial});

  final ApplicantFilters initial;

  static Future<ApplicantFilters?> show(
    BuildContext context, {
    required ApplicantFilters initial,
  }) {
    return showModalBottomSheet<ApplicantFilters>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ApplicantsFilterSheet(initial: initial),
    );
  }

  @override
  State<ApplicantsFilterSheet> createState() => _ApplicantsFilterSheetState();
}

class _ApplicantsFilterSheetState extends State<ApplicantsFilterSheet> {
  late ApplicantFilters _draft = widget.initial;
  List<String> _skillOptions = const [];

  @override
  void initState() {
    super.initState();
    _loadSkills();
  }

  Future<void> _loadSkills() async {
    final json = await ProfileJson.load();
    if (mounted) setState(() => _skillOptions = json.skills);
  }

  Future<void> _pickSkills() async {
    final result = await JobOptionPickerSheet.show(
      context,
      title: 'Skills',
      options: _skillOptions,
      selected: _draft.skills,
      isMulti: true,
    );
    if (result != null) {
      setState(() => _draft = _draft.copyWith(skills: result));
    }
  }

  void _removeSkill(String skill) => setState(
    () => _draft = _draft.copyWith(
      skills: _draft.skills.where((s) => s != skill).toList(),
    ),
  );

  void _addCity(String city) {
    if (_draft.cities.contains(city)) return;
    setState(() => _draft = _draft.copyWith(cities: [..._draft.cities, city]));
  }

  void _removeCity(String city) => setState(
    () => _draft = _draft.copyWith(
      cities: _draft.cities.where((c) => c != city).toList(),
    ),
  );

  void _handleClear() => Navigator.pop(context, const ApplicantFilters());

  void _handleApply() {
    if (_draft.isEmpty) {
      showToast(context, kFilterNeedsOption);
      return;
    }
    Navigator.pop(context, _draft);
  }

  @override
  Widget build(BuildContext context) {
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
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              JobSheetHeader(
                title: 'Filter',
                trailing: TextButton(
                  onPressed: _handleClear,
                  child: Text(
                    'Clear all',
                    style: AppText.labelLarge.copyWith(
                      fontSize: 13,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FilterChipsField(
                        label: 'Skills',
                        hint: 'Select your skills',
                        values: _draft.skills,
                        onTap: _pickSkills,
                        onRemove: _removeSkill,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      FilterCityField(
                        cities: _draft.cities,
                        onAdd: _addCity,
                        onRemove: _removeCity,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              const Divider(height: 1),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: JobActionButton(
                      label: 'Clear',
                      style: JobActionStyle.outline,
                      onPressed: _handleClear,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    flex: 2,
                    child: JobActionButton(
                      label: 'Apply filter',
                      onPressed: _handleApply,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
