import 'package:flutter/material.dart';

import '../../../../public/app_icons.dart';
import '../../../../stylesheet/app_colors.dart';
import '../../../../stylesheet/app_text.dart';

const double _kTile = 56;

/// Top of the review card: the organisation's initials, the job title and a
/// line such as "Northwind Labs · Hybrid · Bengaluru, Mumbai".
class ReviewHeader extends StatelessWidget {
  const ReviewHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.companyName,
  });

  final String title;
  final String subtitle;
  final String companyName;

  String get _initials {
    final words = companyName
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    return words.take(2).map((w) => w[0].toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context) {
    final initials = _initials;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: _kTile,
          height: _kTile,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(16),
          ),
          child: initials.isEmpty
              ? const Icon(AppIcons.company, color: AppColors.white)
              : Text(
                  initials,
                  style: AppText.titleMedium.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.white,
                  ),
                ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  title.isEmpty ? 'Untitled job' : title,
                  style: AppText.titleLarge.copyWith(
                    fontSize: 18,
                    color: AppColors.heading,
                  ),
                ),
              ),
              if (subtitle.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: AppText.bodySmall.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    height: 1.4,
                    color: AppColors.subtle,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
