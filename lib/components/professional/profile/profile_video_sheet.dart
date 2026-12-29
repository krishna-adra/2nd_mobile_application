import 'package:flutter/material.dart';

import '../../../config/cdn_url.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../learn/file_video_player.dart';
import 'profile_sheet.dart';
import 'sheet_footer.dart';

const String kVideoIntro =
    'Share a video introducing more about yourself, your experiences, and anything else that might not come across as effectively in writing. Please refrain from sharing any content that incites violence or spreads hate against individuals or groups.';
const String kVideoUploadPrompt = 'Click here to upload video';
const String kVideoMp4Only = '(Only MP4 video format supported)';
const String kVideoUploading =
    'Please avoid refreshing or navigating away while the video is being uploaded';

/// What the user chose in [ProfileVideoSheet].
enum ProfileVideoChoice { upload, delete }

/// The intro video: the player with Replace and Delete when there is one,
/// otherwise the intro text and an upload prompt (web `ProfileVideoCard` and
/// `VideoUploadCard`). Pops a [ProfileVideoChoice] for the caller to run.
class ProfileVideoSheet extends StatelessWidget {
  const ProfileVideoSheet({super.key, required this.videoName});

  final String videoName;

  static Future<ProfileVideoChoice?> show(
    BuildContext context, {
    required String videoName,
  }) => ProfileSheet.show<ProfileVideoChoice>(
    context,
    (_) => ProfileVideoSheet(videoName: videoName),
  );

  @override
  Widget build(BuildContext context) {
    final url = videoName.isEmpty ? null : resolveCdnUrl(videoName);
    return ProfileSheet(
      title: 'Video',
      footer: url == null
          ? const SizedBox.shrink()
          : SheetFooter(
              primaryLabel: 'Replace video',
              onPrimary: () =>
                  Navigator.pop(context, ProfileVideoChoice.upload),
              secondaryLabel: 'Delete',
              secondaryColor: AppColors.error,
              onSecondary: () =>
                  Navigator.pop(context, ProfileVideoChoice.delete),
            ),
      children: [
        if (url != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.button),
            child: FileVideoPlayer(url: url),
          )
        else ...[
          const Text(kVideoIntro, style: AppText.bodyMedium),
          Semantics(
            button: true,
            label: kVideoUploadPrompt,
            child: InkWell(
              onTap: () => Navigator.pop(context, ProfileVideoChoice.upload),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.borderStrong),
                ),
                child: Column(
                  children: [
                    const ExcludeSemantics(
                      child: Icon(
                        AppIcons.upload,
                        size: 28,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      kVideoUploadPrompt,
                      style: AppText.bodyMedium.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Text(kVideoMp4Only, style: AppText.bodySmall),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
