import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/fields/bare_input_decoration.dart';

const double _kBarHeight = 50;
const double _kBadgeSize = 18;
const _kFieldRadius = BorderRadius.all(Radius.circular(8));

/// Search field with an optional orange filter button (and active-count badge).
/// Submitting calls [onSubmitted] even when empty so the caller can warn.
class JobSearchBar extends StatelessWidget {
  const JobSearchBar({
    super.key,
    required this.controller,
    required this.hint,
    required this.onSubmitted,
    required this.onClear,
    this.onFilters,
    this.activeFilterCount = 0,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;
  final VoidCallback? onFilters;
  final int activeFilterCount;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        AppSpacing.md,
        AppSpacing.gutter,
        0,
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: _kBarHeight,
              padding: const EdgeInsets.only(left: AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: _kFieldRadius,
                border: Border.all(color: AppColors.borderStrong),
              ),
              child: Row(
                children: [
                  const Icon(AppIcons.search, size: 22, color: AppColors.muted),
                  const SizedBox(width: AppSpacing.sm - 2),
                  Expanded(
                    child: TextField(
                      controller: controller,
                      textInputAction: TextInputAction.search,
                      onSubmitted: onSubmitted,
                      style: AppText.bodyLarge,
                      decoration: bareInputDecoration(
                        hintText: hint,
                        hintStyle: AppText.bodyLarge.copyWith(
                          color: AppColors.faint,
                        ),
                      ),
                    ),
                  ),
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: controller,
                    builder: (_, value, _) => value.text.isEmpty
                        ? const SizedBox(width: AppSpacing.md)
                        : IconButton(
                            tooltip: 'Clear search',
                            onPressed: onClear,
                            icon: const Icon(
                              AppIcons.close,
                              size: 20,
                              color: AppColors.muted,
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
          if (onFilters != null) ...[
            const SizedBox(width: AppSpacing.sm - 2),
            _FilterButton(count: activeFilterCount, onPressed: onFilters!),
          ],
        ],
      ),
    );
  }
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({required this.count, required this.onPressed});

  final int count;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: count > 0 ? 'Filters, $count active' : 'Filters',
      excludeSemantics: true,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            color: AppColors.action,
            borderRadius: _kFieldRadius,
            child: InkWell(
              borderRadius: _kFieldRadius,
              onTap: onPressed,
              child: const SizedBox(
                width: _kBarHeight,
                height: _kBarHeight,
                child: Icon(AppIcons.filter, size: 22, color: AppColors.white),
              ),
            ),
          ),
          if (count > 0)
            Positioned(
              top: -4,
              right: -4,
              child: Container(
                width: _kBadgeSize,
                height: _kBadgeSize,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.bg, width: 2),
                ),
                child: Text(
                  '$count',
                  style: AppText.eyebrow.copyWith(
                    fontSize: 10,
                    letterSpacing: 0,
                    color: AppColors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
