import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/chips/meta_pill.dart';

const double _kBigRadius = 22;
const double _kAgentIcon = 52;

/// Highlighted "2C Agents" row under the bento tiles.
class AgentsRow extends StatelessWidget {
  const AgentsRow({
    super.key,
    required this.onTap,
    this.onJobScout,
    this.onResumeBuilder,
  });

  final VoidCallback onTap;

  /// Each sub-title links to its own page (web: `page_link`); the whole row
  /// opens the Agents tab.
  final VoidCallback? onJobScout;
  final VoidCallback? onResumeBuilder;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(_kBigRadius);
    return Material(
      color: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: const BorderSide(color: AppColors.action, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Container(
                width: _kAgentIcon,
                height: _kAgentIcon,
                decoration: BoxDecoration(
                  color: AppColors.action,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const ExcludeSemantics(
                  child: Icon(
                    AppIcons.trackChanges,
                    size: 26,
                    color: AppColors.white,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '2C Agents',
                          style: AppText.titleSmall.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const MetaPill(
                          label: 'New',
                          background: AppColors.successTint,
                          foreground: AppColors.success,
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Wrap(
                      spacing: AppSpacing.sm,
                      children: [
                        _SubLink(
                          label: '2C Job Scout',
                          onTap: onJobScout ?? onTap,
                        ),
                        _SubLink(
                          label: '2C Resume Builder',
                          onTap: onResumeBuilder ?? onTap,
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Your AI-powered career agents',
                      style: AppText.bodyMedium.copyWith(
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                AppIcons.chevronRight,
                size: 24,
                color: AppColors.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// An underlined sub-title that opens its own page without opening the row.
class _SubLink extends StatelessWidget {
  const _SubLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      link: true,
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 32),
          child: Align(
            alignment: Alignment.centerLeft,
            widthFactor: 1,
            child: Text(
              label,
              style: AppText.labelLarge.copyWith(
                color: AppColors.primary,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
