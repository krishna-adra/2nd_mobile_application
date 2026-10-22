import 'package:flutter/material.dart';

import '../../../json/professional/agents_json.dart';
import '../../../public/app_icons.dart';
import '../../../public/app_images.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_shadows.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/chips/dot_pill.dart';
import '../../common/chips/meta_pill.dart';

const double _kCardRadius = 22;
const double _kHeroHeight = 160;
const double _kButtonHeight = 52;
const double _kOutlineWidth = 1.5;
const String _kImageAgentTwo = 'agent_two';

/// One agent on the Agents tab: illustration, status pill, copy and action.
/// Live agents get the orange action; the others an outlined "Notify me".
class AgentCard extends StatelessWidget {
  const AgentCard({super.key, required this.info, required this.onPressed});

  final AgentInfo info;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final isLive = info.isLive;
    final radius = BorderRadius.circular(_kCardRadius);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: AppShadows.card,
      ),
      child: Material(
        color: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: const BorderSide(color: AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: _kHeroHeight,
              color: isLive ? AppColors.primary : AppColors.errorTint,
              child: Image.asset(
                info.image == _kImageAgentTwo
                    ? AppImages.agentTwo
                    : AppImages.agentOne,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  isLive
                      ? const DotPill(label: 'Live')
                      : const MetaPill(
                          label: 'Coming soon',
                          icon: AppIcons.schedule,
                          background: AppColors.warningTint,
                          foreground: AppColors.warning,
                        ),
                  const SizedBox(height: 12),
                  Semantics(
                    header: true,
                    child: Text(
                      info.heading,
                      style: AppText.titleMedium.copyWith(height: 1.3),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    info.description,
                    style: AppText.bodyMedium.copyWith(height: 1.55),
                  ),
                  if (isLive) ...[
                    const SizedBox(height: AppSpacing.sm),
                    _ActionButton(
                      label: info.buttonLabel,
                      isLive: true,
                      onPressed: onPressed,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.isLive,
    required this.onPressed,
  });

  final String label;
  final bool isLive;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isLive ? AppColors.action : AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.buttonRadius,
        side: isLive
            ? BorderSide.none
            : const BorderSide(
                color: AppColors.borderStrong,
                width: _kOutlineWidth,
              ),
      ),
      child: InkWell(
        borderRadius: AppRadius.buttonRadius,
        onTap: onPressed,
        child: Container(
          height: _kButtonHeight,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: AppText.bodyLarge.copyWith(
                  fontWeight: FontWeight.w700,
                  color: isLive ? AppColors.white : AppColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
