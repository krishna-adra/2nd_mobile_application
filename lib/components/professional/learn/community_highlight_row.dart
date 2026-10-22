import 'package:flutter/material.dart';

import '../../../models/professional/learn_section.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';

typedef _HighlightStyle = ({IconData icon, Color tint, Color tone});

const double _kIconBox = 40;
const Map<String, _HighlightStyle> _styles = {
  'discussions': (
    icon: AppIcons.community,
    tint: AppColors.primaryTint,
    tone: AppColors.primary,
  ),
  'introductions': (
    icon: AppIcons.rolePartner,
    tint: AppColors.successTint,
    tone: AppColors.success,
  ),
  'meetups': (
    icon: AppIcons.event,
    tint: AppColors.errorTint,
    tone: AppColors.error,
  ),
};

/// Three tiles describing what the 2C Exchange offers.
class CommunityHighlightRow extends StatelessWidget {
  const CommunityHighlightRow({super.key, required this.highlights});

  final List<LearnSection> highlights;

  @override
  Widget build(BuildContext context) {
    final tiles = highlights.where((h) => _styles.containsKey(h.key)).toList();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < tiles.length; i++) ...[
          if (i > 0) const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: SurfaceCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: _kIconBox,
                    height: _kIconBox,
                    decoration: BoxDecoration(
                      color: _styles[tiles[i].key]!.tint,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      _styles[tiles[i].key]!.icon,
                      size: 20,
                      color: _styles[tiles[i].key]!.tone,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    tiles[i].label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.labelLarge.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
