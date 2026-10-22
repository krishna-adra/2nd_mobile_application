import 'package:flutter/material.dart';

import '../../../models/professional/job_country_codes.dart';
import '../../../models/professional/job_filters.dart';
import '../../../models/professional/job_page.dart';
import '../../../public/app_icons.dart';
import '../../../services/common/places_service.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import 'job_action_button.dart';
import 'job_city_picker.dart';
import 'job_filter_chip.dart';
import 'job_filter_row.dart';
import 'job_option_picker_sheet.dart';
import 'job_sheet_header.dart';

const double _kSheetHeightFactor = 0.86;
const String _anyCountry = 'Any country';

/// Filters for All jobs: workplace chips plus rows that open a picker for
/// country, industry, functional specialisation and job type.
class JobFilterSheet extends StatefulWidget {
  const JobFilterSheet({
    super.key,
    required this.initial,
    required this.options,
    required this.workplaceOptions,
    required this.countries,
    this.placesService,
  });

  final JobFilters initial;
  final JobFilterOptions options;
  final List<String> workplaceOptions;
  final List<String> countries;

  /// Test seam for the city search.
  final PlacesService? placesService;

  /// Resolves to the filters to apply, or null if dismissed.
  static Future<JobFilters?> show(
    BuildContext context, {
    required JobFilters initial,
    required JobFilterOptions options,
    required List<String> workplaceOptions,
    required List<String> countries,
    PlacesService? placesService,
  }) {
    return showModalBottomSheet<JobFilters>(
      context: context,
      isScrollControlled: true,
      builder: (_) => JobFilterSheet(
        initial: initial,
        options: options,
        workplaceOptions: workplaceOptions,
        countries: countries,
        placesService: placesService,
      ),
    );
  }

  @override
  State<JobFilterSheet> createState() => _JobFilterSheetState();
}

class _JobFilterSheetState extends State<JobFilterSheet> {
  late JobFilters _draft = widget.initial;

  Future<List<String>?> _pick(
    String title,
    List<String> options,
    List<String> selected, {
    bool isMulti = true,
  }) {
    return JobOptionPickerSheet.show(
      context,
      title: title,
      options: options,
      selected: selected,
      isMulti: isMulti,
    );
  }

  Future<void> _pickCountry() async {
    final result = await _pick('Country', widget.countries, [
      if (_draft.country.isNotEmpty) _draft.country,
    ], isMulti: false);
    if (result != null) {
      setState(
        () => _draft = _draft.copyWith(
          country: result.isEmpty ? '' : result.first,
        ),
      );
    }
  }

  Future<void> _pickSectors() async {
    final result = await _pick(
      'Industry',
      widget.options.sectors,
      _draft.sectors,
    );
    if (result != null) {
      setState(() => _draft = _draft.copyWith(sectors: result));
    }
  }

  Future<void> _pickSpecialisations() async {
    final result = await _pick(
      'Functional specialisation',
      widget.options.specialisations,
      _draft.specialisations,
    );
    if (result != null) {
      setState(() => _draft = _draft.copyWith(specialisations: result));
    }
  }

  Future<void> _pickJobTypes() async {
    final result = await _pick(
      'Job type',
      widget.options.jobTypes,
      _draft.jobTypes,
    );
    if (result != null) {
      setState(() => _draft = _draft.copyWith(jobTypes: result));
    }
  }

  void _toggleWorkplace(String option) {
    final current = _draft.workplaceTypes;
    setState(
      () => _draft = _draft.copyWith(
        workplaceTypes: current.contains(option)
            ? current.where((o) => o != option).toList()
            : [...current, option],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * _kSheetHeightFactor,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              JobSheetHeader(
                title: 'Filters',
                trailing: TextButton(
                  onPressed: () => setState(() => _draft = const JobFilters()),
                  child: Text(
                    'Reset',
                    style: AppText.labelLarge.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  children: [
                    Text(
                      'WORKPLACE',
                      style: AppText.eyebrow.copyWith(letterSpacing: 1.2),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.xs,
                      children: [
                        for (final option in widget.workplaceOptions)
                          JobFilterChip(
                            label: option,
                            isSelected: _draft.workplaceTypes.contains(option),
                            leadingIcon: AppIcons.check,
                            onTap: () => _toggleWorkplace(option),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'REFINE',
                      style: AppText.eyebrow.copyWith(letterSpacing: 1.2),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    JobFilterRow(
                      label: 'Country',
                      value: _draft.country.isEmpty
                          ? _anyCountry
                          : _draft.country,
                      hasValue: _draft.country.isNotEmpty,
                      onTap: _pickCountry,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    JobCityPicker(
                      cities: _draft.cities,
                      countryCode: kJobCountryCodes[_draft.country],
                      service: widget.placesService,
                      onChanged: (v) =>
                          setState(() => _draft = _draft.copyWith(cities: v)),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    JobFilterRow(
                      label: 'Industry',
                      value: _summary(_draft.sectors, 'Any industry'),
                      hasValue: _draft.sectors.isNotEmpty,
                      onTap: _pickSectors,
                    ),
                    JobFilterRow(
                      label: 'Functional specialisation',
                      value: _summary(_draft.specialisations, 'Any'),
                      hasValue: _draft.specialisations.isNotEmpty,
                      onTap: _pickSpecialisations,
                    ),
                    JobFilterRow(
                      label: 'Job type',
                      value: _summary(_draft.jobTypes, 'Any type'),
                      hasValue: _draft.jobTypes.isNotEmpty,
                      onTap: _pickJobTypes,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: Row(
                  children: [
                    JobActionButton(
                      label: 'Clear',
                      style: JobActionStyle.outline,
                      onPressed: () =>
                          Navigator.pop(context, const JobFilters()),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: JobActionButton(
                        label: 'Show jobs',
                        onPressed: () => Navigator.pop(context, _draft),
                      ),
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

  String _summary(List<String> values, String empty) =>
      values.isEmpty ? empty : values.join(', ');
}
