import 'package:flutter/material.dart';

import '../../../models/common/place_pick.dart';
import '../../../public/app_icons.dart';
import '../../../services/common/places_service.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../common/fields/location_field.dart';
import '../../professional/jobs/job_action_button.dart';
import '../../professional/jobs/job_filter_chip.dart';
import '../common/employer_sheet.dart';

const double _kDoneHeight = 60;

/// Adds cities to the pool filter, one search at a time, shown as removable
/// chips. Pops with the list of "City, Country" strings. Without a Places key
/// the field is plain text and the typed city is added on Done.
class PoolCitySheet extends StatefulWidget {
  const PoolCitySheet({
    super.key,
    required this.initial,
    this.countryCode,
    this.service,
  });

  final List<String> initial;

  /// ISO alpha-2 restriction of the search, empty for none.
  final String? countryCode;

  /// Test seam for the place search.
  final PlacesService? service;

  static Future<List<String>?> show(
    BuildContext context, {
    required List<String> initial,
    String? countryCode,
    PlacesService? service,
  }) {
    return EmployerSheet.show<List<String>>(
      context,
      builder: (_) => PoolCitySheet(
        initial: initial,
        countryCode: countryCode,
        service: service,
      ),
    );
  }

  @override
  State<PoolCitySheet> createState() => _PoolCitySheetState();
}

class _PoolCitySheetState extends State<PoolCitySheet> {
  late final List<String> _cities = List.of(widget.initial);
  String _typed = '';

  void _handlePick(PlacePick pick) {
    if (pick.country.isEmpty) {
      _typed = pick.city.trim();
      return;
    }
    final label = '${pick.city}, ${pick.country}';
    if (!_cities.contains(label)) setState(() => _cities.add(label));
  }

  void _remove(String city) => setState(() => _cities.remove(city));

  void _done() {
    if (_typed.isNotEmpty && !_cities.contains(_typed)) _cities.add(_typed);
    Navigator.pop(context, _cities);
  }

  @override
  Widget build(BuildContext context) {
    return EmployerSheet(
      title: 'City',
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LocationField(
              label: 'Add a city',
              hint: 'Select your city',
              countryCode: widget.countryCode,
              service: widget.service,
              onSelected: _handlePick,
            ),
            if (_cities.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                children: [
                  for (final city in _cities)
                    JobFilterChip(
                      label: city,
                      isSelected: true,
                      trailingIcon: AppIcons.close,
                      semanticHint: 'Removes this city',
                      onTap: () => _remove(city),
                    ),
                ],
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            JobActionButton(
              label: 'Done',
              height: _kDoneHeight,
              onPressed: _done,
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }
}
