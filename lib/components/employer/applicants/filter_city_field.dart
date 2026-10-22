import 'package:flutter/material.dart';

import '../../../models/common/place_pick.dart';
import '../../../services/common/places_service.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../common/fields/location_field.dart';
import 'filter_chip_wrap.dart';

const String _kLabel = 'City';
const String _kHint = 'Select your city';

/// Adds cities one by one to the applicants filter through [LocationField]
/// suggestions. Chosen cities show as removable chips.
class FilterCityField extends StatefulWidget {
  const FilterCityField({
    super.key,
    required this.cities,
    required this.onAdd,
    required this.onRemove,
  });

  final List<String> cities;

  /// Receives "City, Country" as the web builds it.
  final ValueChanged<String> onAdd;
  final ValueChanged<String> onRemove;

  @override
  State<FilterCityField> createState() => _FilterCityFieldState();
}

class _FilterCityFieldState extends State<FilterCityField> {
  final PlacesService _service = PlacesService();
  void _handlePicked(PlacePick pick) {
    final label = pick.country.isEmpty
        ? pick.city
        : '${pick.city}, ${pick.country}';
    if (label.trim().isNotEmpty) widget.onAdd(label.trim());
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LocationField(
          label: _kLabel,
          hint: _kHint,
          service: _service,
          onSelected: _handlePicked,
        ),
        if (widget.cities.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs),
          FilterChipWrap(values: widget.cities, onRemove: widget.onRemove),
        ],
      ],
    );
  }
}
