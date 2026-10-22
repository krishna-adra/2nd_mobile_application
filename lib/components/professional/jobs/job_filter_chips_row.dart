import 'package:flutter/material.dart';

import '../../../models/professional/job_filters.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_spacing.dart';
import 'job_filter_chip.dart';

const double _kRowHeight = 44;

/// Horizontal strip under the search bar: one removable chip per active
/// filter value, then shortcuts that open the Filters sheet.
class JobFilterChipsRow extends StatelessWidget {
  const JobFilterChipsRow({
    super.key,
    required this.filters,
    required this.onChanged,
    required this.onOpenFilters,
  });

  final JobFilters filters;
  final ValueChanged<JobFilters> onChanged;
  final VoidCallback onOpenFilters;

  List<String> _without(List<String> values, String value) =>
      values.where((v) => v != value).toList();

  @override
  Widget build(BuildContext context) {
    final chips = <Widget>[
      if (filters.country.isNotEmpty)
        _removable(
          filters.country,
          () => onChanged(filters.copyWith(country: '')),
        ),
      for (final v in filters.workplaceTypes)
        _removable(
          v,
          () => onChanged(
            filters.copyWith(
              workplaceTypes: _without(filters.workplaceTypes, v),
            ),
          ),
        ),
      for (final v in filters.cities)
        _removable(
          v,
          () =>
              onChanged(filters.copyWith(cities: _without(filters.cities, v))),
        ),
      for (final v in filters.sectors)
        _removable(
          v,
          () => onChanged(
            filters.copyWith(sectors: _without(filters.sectors, v)),
          ),
        ),
      for (final v in filters.specialisations)
        _removable(
          v,
          () => onChanged(
            filters.copyWith(
              specialisations: _without(filters.specialisations, v),
            ),
          ),
        ),
      for (final v in filters.jobTypes)
        _removable(
          v,
          () => onChanged(
            filters.copyWith(jobTypes: _without(filters.jobTypes, v)),
          ),
        ),
      if (filters.sectors.isEmpty) _shortcut('Industry'),
      if (filters.cities.isEmpty) _shortcut('City'),
      if (filters.jobTypes.isEmpty) _shortcut('Job type'),
    ];
    return SizedBox(
      height: _kRowHeight,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: AppSpacing.screenPadding,
        itemCount: chips.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.xs),
        itemBuilder: (_, i) => chips[i],
      ),
    );
  }

  Widget _removable(String label, VoidCallback onRemove) => JobFilterChip(
    label: label,
    isSelected: true,
    trailingIcon: AppIcons.close,
    semanticHint: 'Remove filter',
    onTap: onRemove,
  );

  Widget _shortcut(String label) => JobFilterChip(
    label: label,
    isSelected: false,
    trailingIcon: AppIcons.expandMore,
    semanticHint: 'Open filters',
    onTap: onOpenFilters,
  );
}
