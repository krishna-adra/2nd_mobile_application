import 'package:flutter/material.dart';

import '../../../json/common/auth_json.dart';
import '../../../json/employer/pool_profile_json.dart';
import '../../../models/employer/pool_filters.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';
import '../../professional/jobs/job_option_picker_sheet.dart';
import '../common/employer_footer_buttons.dart';
import '../common/employer_sheet.dart';
import 'pool_city_sheet.dart';
import 'pool_filter_row.dart';

const double _kTopGap = 96;
const double _kClearWidth = 110;

/// "Filter" sheet of the talent pool (board App-Emp-PoolFilter): country,
/// city, gender, industry, sectors, experience and functional specialisation,
/// each opening its own picker. Pops with the filters to apply.
class PoolFilterSheet extends StatefulWidget {
  const PoolFilterSheet({
    super.key,
    required this.initial,
    required this.auth,
    required this.data,
  });

  final PoolFilters initial;
  final AuthJson auth;
  final PoolProfileJson data;

  static Future<PoolFilters?> show(
    BuildContext context, {
    required PoolFilters initial,
    required AuthJson auth,
    required PoolProfileJson data,
  }) {
    return EmployerSheet.show<PoolFilters>(
      context,
      topGap: _kTopGap,
      builder: (_) => PoolFilterSheet(initial: initial, auth: auth, data: data),
    );
  }

  @override
  State<PoolFilterSheet> createState() => _PoolFilterSheetState();
}

class _PoolFilterSheetState extends State<PoolFilterSheet> {
  late PoolFilters _draft = widget.initial;

  List<String> _labels(List<Option> options) => [
    for (final o in options) o.label,
  ];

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
    final countries = [for (final c in widget.data.countries) c.label];
    final result = await _pick('Country', countries, [
      if (_draft.country.isNotEmpty) _draft.country,
    ], isMulti: false);
    if (result != null && mounted) {
      setState(
        () => _draft = _draft.copyWith(country: result.firstOrNull ?? ''),
      );
    }
  }

  Future<void> _pickCity() async {
    final code = widget.data.countries
        .where((c) => c.label == _draft.country)
        .firstOrNull
        ?.code;
    final result = await PoolCitySheet.show(
      context,
      initial: _draft.cities,
      countryCode: code,
    );
    if (result != null && mounted) {
      setState(() => _draft = _draft.copyWith(cities: result));
    }
  }

  Future<void> _pickList(
    String title,
    List<String> options,
    List<String> current,
    PoolFilters Function(List<String>) apply, {
    bool isMulti = true,
  }) async {
    final result = await _pick(title, options, current, isMulti: isMulti);
    if (result != null && mounted) setState(() => _draft = apply(result));
  }

  String _join(List<String> values) => values.join(', ');

  @override
  Widget build(BuildContext context) {
    final d = _draft;
    return EmployerSheet(
      title: 'Filter',
      isFullHeight: true,
      trailing: TextButton(
        onPressed: () => setState(() => _draft = const PoolFilters()),
        child: Text(
          'Reset',
          style: AppText.labelLarge.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: AppColors.primaryDark,
          ),
        ),
      ),
      footer: EmployerFooterButtons(
        secondaryLabel: 'Clear',
        secondaryWidth: _kClearWidth,
        onSecondary: () => Navigator.pop(context, const PoolFilters()),
        primaryLabel: 'Apply filter',
        onPrimary: () => Navigator.pop(context, _draft),
      ),
      child: ListView(
        children: [
          PoolFilterRow(
            label: 'Country',
            value: d.country,
            placeholder: 'Select your country',
            onTap: _pickCountry,
          ),
          PoolFilterRow(
            label: 'City',
            value: _join(d.cities),
            placeholder: 'Select your city',
            onTap: _pickCity,
          ),
          PoolFilterRow(
            label: 'Gender',
            value: _join(d.genders),
            placeholder: 'Select',
            onTap: () => _pickList(
              'Gender',
              _labels(widget.auth.genders),
              d.genders,
              (v) => d.copyWith(genders: v),
              isMulti: false,
            ),
          ),
          PoolFilterRow(
            label: 'Industry',
            value: _join(d.industries),
            placeholder: 'Select your industry',
            onTap: () => _pickList(
              'Industry',
              _labels(widget.auth.industries),
              d.industries,
              (v) => d.copyWith(industries: v),
            ),
          ),
          PoolFilterRow(
            label: 'Sectors',
            value: _join(d.sectors),
            placeholder: 'Select your sectors',
            onTap: () => _pickList(
              'Sectors',
              _labels(widget.auth.sectors),
              d.sectors,
              (v) => d.copyWith(sectors: v),
            ),
          ),
          PoolFilterRow(
            label: 'Experience',
            value: _join(d.experience),
            placeholder: 'Select experience',
            onTap: () => _pickList(
              'Experience',
              _labels(widget.data.experienceOptions),
              d.experience,
              (v) => d.copyWith(experience: v),
            ),
          ),
          PoolFilterRow(
            label: 'Functional specialization',
            value: _join(d.specializations),
            placeholder: 'Select functional specialization',
            onTap: () => _pickList(
              'Functional specialization',
              _labels(widget.auth.functionalSpecializations),
              d.specializations,
              (v) => d.copyWith(specializations: v),
            ),
          ),
        ],
      ),
    );
  }
}
