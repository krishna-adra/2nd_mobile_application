import 'package:flutter/material.dart';

import '../../../models/professional/profile_data.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/buttons/busy_icon_button.dart';
import 'resume_tab_parts.dart';

const double _kIconBox = 44;
const double _kActionSize = 40;

const String kResumeOwnFileNote = 'Your own file, as uploaded';
const String kResumeParsingNote =
    'Please avoid refreshing or navigating away while the resume is being parsed';
const String kResumeUploadPrompt = 'Click here to upload resume';
const String kResumePdfOnly = '(Only PDF format is supported)';
const String kResumeConvertHint =
    'Please convert your resume to PDF format using this link';
const String kResumeConvertUrl = 'https://www.freepdfconvert.com/';

/// "Your Resume" tab of the Me tab's resume card: the uploaded file with view,
/// download, replace and delete buttons, or the upload prompt when there is
/// none. While [isBusy] the buttons are replaced by a spinner, and
/// [isParsing] adds the "do not leave" text. The surrounding card is drawn by
/// the tabs.
class ResumeCard extends StatelessWidget {
  const ResumeCard({
    super.key,
    required this.profile,
    required this.onUpload,
    required this.onDelete,
    this.onView,
    this.onDownload,
    this.onOpenConverter,
    this.isBusy = false,
    this.isParsing = false,
    this.isDeleting = false,
  });

  final ProfileData profile;
  final VoidCallback onUpload;
  final VoidCallback onDelete;

  /// Opens the resume in the in-app viewer; the button shows only when given.
  final VoidCallback? onView;

  /// Saves the resume file; the "Download PDF" button shows only when given.
  final VoidCallback? onDownload;

  /// Opens the PDF converter site from the empty state.
  final VoidCallback? onOpenConverter;
  final bool isBusy;

  /// The uploaded resume is being parsed: the "avoid refreshing" text shows.
  final bool isParsing;

  /// The resume delete is running: its icon shows a spinner, upload stays usable.
  final bool isDeleting;

  @override
  Widget build(BuildContext context) {
    final hasResume = profile.resumeName.isNotEmpty;
    final uploaded = profile.resumeUploadDate.isEmpty
        ? 'Resume'
        : 'Resume · uploaded ${profile.resumeUploadDate}';
    if (!hasResume && !isBusy) return _empty();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: _kIconBox,
              height: _kIconBox,
              decoration: BoxDecoration(
                color: AppColors.primaryTint,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const ExcludeSemantics(
                child: Icon(
                  AppIcons.description,
                  size: 24,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hasResume ? profile.resumeName : 'Uploading your resume',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.bodyMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  Text(uploaded, style: AppText.bodySmall),
                ],
              ),
            ),
            if (isBusy)
              const SizedBox(
                width: _kActionSize,
                height: _kActionSize,
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.sm),
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                ),
              )
            else ...[
              if (hasResume && onView != null) ...[
                _RoundAction(
                  icon: AppIcons.visibility,
                  label: 'View resume',
                  color: AppColors.ink,
                  onPressed: onView!,
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
              _RoundAction(
                icon: AppIcons.upload,
                label: hasResume ? 'Replace resume' : 'Upload resume',
                color: AppColors.ink,
                onPressed: onUpload,
              ),
            ],
            if (hasResume && !isBusy) ...[
              const SizedBox(width: AppSpacing.xs),
              BusyIconButton(
                icon: AppIcons.delete,
                label: 'Delete resume',
                onPressed: onDelete,
                isBusy: isDeleting,
                iconSize: 22,
                background: AppColors.white,
                borderColor: AppColors.border,
              ),
            ],
          ],
        ),
        if (isParsing)
          const Padding(
            padding: EdgeInsets.only(top: AppSpacing.sm),
            child: Text(kResumeParsingNote, style: AppText.bodySmall),
          ),
        if (shouldShowResumeParseError(profile))
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Text(
              profile.resumeParseError,
              style: AppText.bodySmall.copyWith(color: AppColors.error),
            ),
          ),
        if (hasResume && !isBusy && onDownload != null) ...[
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: double.infinity,
            child: ResumeDownloadButton(
              label: 'Download PDF',
              isPrimary: true,
              onPressed: onDownload,
            ),
          ),
          const ResumeTabNote(kResumeOwnFileNote),
        ],
      ],
    );
  }

  /// No resume yet: tap to upload, with the PDF-only hint and converter link.
  Widget _empty() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Semantics(
        button: true,
        label: kResumeUploadPrompt,
        child: InkWell(
          onTap: onUpload,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              vertical: AppSpacing.lg,
              horizontal: AppSpacing.md,
            ),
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
                  kResumeUploadPrompt,
                  textAlign: TextAlign.center,
                  style: AppText.bodyMedium.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Text(
                  kResumePdfOnly,
                  textAlign: TextAlign.center,
                  style: AppText.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
      const SizedBox(height: AppSpacing.sm),
      const Text(kResumeConvertHint, style: AppText.bodySmall),
      if (onOpenConverter != null)
        ResumeLink(label: 'Click here', onTap: onOpenConverter!),
    ],
  );
}

/// Web parity: the parse error shows only while a resume is uploaded.
bool shouldShowResumeParseError(ProfileData profile) =>
    profile.resumeName.isNotEmpty && profile.resumeParseError.isNotEmpty;

class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: label,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: AppColors.white,
        side: const BorderSide(color: AppColors.border),
        fixedSize: const Size(_kActionSize, _kActionSize),
      ),
      icon: Icon(icon, size: 22, color: color),
    );
  }
}
