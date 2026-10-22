import 'package:flutter/material.dart';

import '../../../models/common/place_pick.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/fields/field_requirement.dart';
import '../../common/fields/location_field.dart';
import 'post_removable_chip.dart';

/// Several cities for one job (web: `multiple_location`). Picking a place
/// adds "City, Country" as a removable chip. Suggestions come from Google
/// Places (or the keyless fallback inside [LocationField]).
class PostLocationPicker extends StatelessWidget {
  const PostLocationPicker({
    super.key,
    required this.locations,
    required this.onAdd,
    required this.onRemove,
    this.errorText,
  });

  final List<String> locations;
  final ValueChanged<String> onAdd;
  final ValueChanged<String> onRemove;
  final String? errorText;

  void _handlePicked(PlacePick pick) {
    final city = pick.city.trim();
    if (city.isEmpty) return;
    onAdd(pick.country.isEmpty ? city : '$city, ${pick.country}');
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LocationField(
          label: 'Location',
          requirement: FieldRequirement.required,
          hint: 'Search a city',
          errorText: errorText,
          onSelected: _handlePicked,
        ),
        const SizedBox(height: 6),
        Text(
          'Add one or more cities. Pick a suggestion to add it.',
          style: AppText.bodySmall.copyWith(
            fontWeight: FontWeight.w500,
            color: AppColors.subtle,
          ),
        ),
        if (locations.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final city in locations)
                PostRemovableChip(label: city, onRemove: () => onRemove(city)),
            ],
          ),
        ],
      ],
    );
  }
}
