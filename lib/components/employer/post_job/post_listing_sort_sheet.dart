import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../store/employer/post_listings_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../common/employer_sheet.dart';

/// Sort choices of a saved list, as a bottom sheet. Resolves to the chosen
/// order, or null when dismissed.
Future<ListingSort?> showPostListingSortSheet(
  BuildContext context, {
  required ListingSort current,
}) {
  return EmployerSheet.show<ListingSort>(
    context,
    builder: (_) => _SortSheet(current: current),
  );
}

class _SortSheet extends StatelessWidget {
  const _SortSheet({required this.current});

  final ListingSort current;

  @override
  Widget build(BuildContext context) {
    return EmployerSheet(
      title: 'Sort by',
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
        children: [
          for (final sort in ListingSort.values)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                sort.label,
                style: AppText.bodyLarge.copyWith(
                  fontWeight: sort == current
                      ? FontWeight.w800
                      : FontWeight.w500,
                ),
              ),
              trailing: sort == current
                  ? const Icon(AppIcons.check, color: AppColors.primary)
                  : null,
              selected: sort == current,
              onTap: () => Navigator.pop(context, sort),
            ),
        ],
      ),
    );
  }
}
