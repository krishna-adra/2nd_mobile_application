import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../utils/toast.dart';
import '../../common/cards/surface_card.dart';

const double _kLinkHeight = 52;

/// "Share this job": the public link with a Copy button (board
/// App-Emp-PostSuccess). Sharing to other apps needs a package that is not
/// approved yet, so only copying is offered.
class PostShareCard extends StatelessWidget {
  const PostShareCard({super.key, required this.link});

  final String link;

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: link));
    if (context.mounted) showToast(context, 'Job link copied');
  }

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Share this job',
            style: AppText.bodyLarge.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: AppColors.heading,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            height: _kLinkHeight,
            padding: const EdgeInsets.only(left: 14, right: 6),
            decoration: BoxDecoration(
              color: AppColors.bg,
              borderRadius: BorderRadius.circular(AppRadius.field),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    link,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.bodyLarge.copyWith(
                      fontSize: 13,
                      color: AppColors.heading,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _copy(context),
                  icon: const Icon(AppIcons.copy, size: 18),
                  label: Text(
                    'Copy',
                    style: AppText.labelLarge.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.primaryTint,
                    foregroundColor: AppColors.primaryDark,
                    minimumSize: const Size(0, 40),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.field),
                    ),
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
