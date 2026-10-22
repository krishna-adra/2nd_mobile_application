import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';

const double _kTileSize = 48;
const double _kTileRadius = 16;
const double _kTileIcon = 24;

/// One "Pro tip" of the signup success page: a tinted icon tile beside a bold
/// title and a short explanation.
class EmployerTipCard extends StatelessWidget {
  const EmployerTipCard({
    super.key,
    required this.icon,
    required this.tint,
    required this.title,
    required this.content,
  });

  final IconData icon;
  final Color tint;
  final String title;
  final String content;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: _kTileSize,
            height: _kTileSize,
            decoration: BoxDecoration(
              color: tint,
              borderRadius: BorderRadius.circular(_kTileRadius),
            ),
            child: ExcludeSemantics(
              child: Icon(icon, size: _kTileIcon, color: AppColors.ink),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppText.bodyLarge.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  content,
                  style: AppText.bodyMedium.copyWith(
                    fontSize: 12,
                    height: 1.5,
                    color: AppColors.subtle,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
