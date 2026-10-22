import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../professional/jobs/job_action_button.dart';

const double _kCircle = 96;
const double _kIcon = 48;
const double _kButtonHeight = 60;

/// Nothing to show in the pool. With a search or filter applied it offers to
/// clear the filters or edit the search (board App-Emp-PoolEmpty); without one
/// it is a plain "check back" message.
class PoolEmptyView extends StatelessWidget {
  const PoolEmptyView({
    super.key,
    required this.hasQuery,
    required this.hasFilters,
    required this.onClearFilters,
    required this.onEditSearch,
  });

  final bool hasQuery;
  final bool hasFilters;
  final VoidCallback onClearFilters;
  final VoidCallback onEditSearch;

  @override
  Widget build(BuildContext context) {
    final title = hasQuery
        ? 'No profiles match your search'
        : 'No profiles yet';
    final message = hasQuery
        ? 'Try fewer keywords, a wider experience range or a different city.${hasFilters ? ' You can also clear the filters to see all profiles.' : ''}'
        : 'New professionals join the pool every week. Check back soon.';
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, AppSpacing.section, 28, 0),
      child: Column(
        children: [
          ExcludeSemantics(
            child: Container(
              width: _kCircle,
              height: _kCircle,
              decoration: const BoxDecoration(
                color: AppColors.primaryTint,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                AppIcons.personSearch,
                size: _kIcon,
                color: AppColors.primaryDark,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Semantics(
            header: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: AppText.titleLarge.copyWith(
                fontSize: 18,
                height: 1.25,
                letterSpacing: -0.2,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppText.bodyMedium.copyWith(height: 1.55),
          ),
          if (hasQuery) ...[
            const SizedBox(height: AppSpacing.md),
            if (hasFilters) ...[
              SizedBox(
                width: double.infinity,
                child: JobActionButton(
                  label: 'Clear all filters',
                  height: _kButtonHeight,
                  onPressed: onClearFilters,
                ),
              ),
              const SizedBox(height: 10),
            ],
            SizedBox(
              width: double.infinity,
              child: JobActionButton(
                label: 'Edit search',
                style: JobActionStyle.outline,
                height: _kButtonHeight,
                onPressed: onEditSearch,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
