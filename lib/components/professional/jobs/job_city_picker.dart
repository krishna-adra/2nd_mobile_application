import 'package:flutter/material.dart';

import '../../../models/common/place_pick.dart';
import '../../../public/app_icons.dart';
import '../../../services/common/places_service.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/fields/location_field.dart';
import 'job_filter_chip.dart';

/// The web allows at most five cities in a jobs filter.
const int kMaxJobCities = 5;

/// "City, Country" label of a picked place, as the web builds it.
String jobCityLabel(PlacePick pick) {
  final city = pick.city.trim();
  final country = pick.country.trim();
  return country.isEmpty ? city : '$city, $country';
}

/// Multi-city filter (web: `multiple_location`). Tapping the field opens the
/// location search; a pick adds a removable "City, Country" chip, duplicates
/// are ignored and the field locks at [kMaxJobCities].
class JobCityPicker extends StatelessWidget {
  const JobCityPicker({
    super.key,
    required this.cities,
    required this.onChanged,
    this.countryCode,
    this.service,
  });

  final List<String> cities;
  final ValueChanged<List<String>> onChanged;

  /// ISO alpha-2 code of the selected country, restricts the suggestions.
  final String? countryCode;

  /// Test seam for the places service.
  final PlacesService? service;

  void _handlePicked(PlacePick pick) {
    final label = jobCityLabel(pick);
    if (label.isEmpty || cities.contains(label)) return;
    onChanged([...cities, label]);
  }

  void _handleRemove(String city) =>
      onChanged(cities.where((c) => c != city).toList());

  @override
  Widget build(BuildContext context) {
    final isFull = cities.length >= kMaxJobCities;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LocationField(
          label: 'City',
          hint: 'Search a city',
          enabled: !isFull,
          countryCode: countryCode,
          service: service,
          onSelected: _handlePicked,
        ),
        if (isFull)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Text(
              'You can add up to $kMaxJobCities cities.',
              style: AppText.bodySmall.copyWith(color: AppColors.muted),
            ),
          ),
        if (cities.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final city in cities)
                  JobFilterChip(
                    label: city,
                    isSelected: true,
                    trailingIcon: AppIcons.close,
                    semanticHint: 'Remove city',
                    onTap: () => _handleRemove(city),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
