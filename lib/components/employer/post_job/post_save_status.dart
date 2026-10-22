import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';

const Duration _kJustNow = Duration(minutes: 1);
const double _kIconSize = 16;

/// "Draft saved · 2 minutes ago", for a status line.
String savedLabel(DateTime? savedAt, {DateTime? now}) {
  if (savedAt == null) return 'Draft saved';
  final age = (now ?? DateTime.now()).difference(savedAt);
  if (age < _kJustNow) return 'Draft saved · just now';
  final minutes = age.inMinutes;
  if (minutes < 60) {
    return 'Draft saved · $minutes ${minutes == 1 ? 'minute' : 'minutes'} ago';
  }
  return 'Draft saved · earlier';
}

/// One centred line above the footer buttons: an icon and a short text.
/// While [isBusy] the icon spins.
class PostStatusLine extends StatelessWidget {
  const PostStatusLine({
    super.key,
    required this.icon,
    required this.text,
    this.isBusy = false,
  });

  final IconData icon;
  final String text;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final glyph = Icon(icon, size: _kIconSize, color: AppColors.subtle);
    return Semantics(
      liveRegion: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          isBusy
              ? const SizedBox(
                  width: _kIconSize,
                  height: _kIconSize,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.subtle,
                  ),
                )
              : glyph,
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              style: AppText.bodySmall.copyWith(color: AppColors.subtle),
            ),
          ),
        ],
      ),
    );
  }
}
