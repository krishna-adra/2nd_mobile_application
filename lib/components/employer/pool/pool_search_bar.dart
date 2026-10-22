import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/fields/bare_input_decoration.dart';

const double _kBarHeight = 50;
const double _kBadgeSize = 18;
const String _kHint = 'e.g. CHRO with Fintech and Startup experience';
const String _kHelp =
    'Search by skills, experience, education or organisation names.';

/// Pool search box with the orange filter button (and active-count badge) and
/// a one-line help text under it. Submitting calls [onSubmitted] even when
/// empty so the screen can warn.
class PoolSearchBar extends StatelessWidget {
  const PoolSearchBar({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onSubmitted,
    required this.onClear,
    required this.onFilters,
    required this.activeFilterCount,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;
  final VoidCallback onFilters;
  final int activeFilterCount;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        AppSpacing.xxs,
        AppSpacing.gutter,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _SearchBox(
                  controller: controller,
                  focusNode: focusNode,
                  onSubmitted: onSubmitted,
                  onClear: onClear,
                ),
              ),
              const SizedBox(width: 10),
              _FilterButton(count: activeFilterCount, onPressed: onFilters),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 1),
                child: Icon(
                  AppIcons.infoFilled,
                  size: 16,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  _kHelp,
                  style: AppText.bodySmall.copyWith(
                    height: 1.45,
                    fontWeight: FontWeight.w500,
                    color: AppColors.subtle,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SearchBox extends StatelessWidget {
  const _SearchBox({
    required this.controller,
    required this.focusNode,
    required this.onSubmitted,
    required this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: _kBarHeight,
      padding: const EdgeInsets.only(left: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadius.controlRadius,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(AppIcons.search, size: 22, color: AppColors.muted),
          const SizedBox(width: 10),
          Expanded(
            child: Semantics(
              label: 'Search the talent pool',
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                keyboardType: TextInputType.text,
                textInputAction: TextInputAction.search,
                onSubmitted: onSubmitted,
                style: AppText.bodyLarge,
                decoration: bareInputDecoration(
                  hintText: _kHint,
                  hintStyle: AppText.bodyLarge.copyWith(color: AppColors.faint),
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
            borderRadius: AppRadius.controlRadius,
            child: InkWell(
              borderRadius: AppRadius.controlRadius,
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
              top: -AppSpacing.xxs,
              right: -AppSpacing.xxs,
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
