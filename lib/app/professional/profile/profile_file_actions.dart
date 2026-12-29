import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/employer/applicants/document_viewer_screen.dart';
import '../../../components/professional/profile/confirm_delete.dart';
import '../../../components/professional/profile/confirm_resume_upload.dart';
import '../../../components/professional/profile/photo_options_sheet.dart';
import '../../../components/professional/profile/profile_video_sheet.dart';
import '../../../models/employer/applicant_media.dart';
import '../../../models/professional/profile_data.dart';
import '../../../store/professional/profile_store.dart';
import '../../../utils/download_trigger.dart';
import '../../../utils/pick_file.dart';
import '../../../utils/toast.dart';
import '../../../validate/common/file_rules.dart';

const String _kResumeFolder = 'professional/resume/';
const String _kDefaultPhotoName = 'default_profile_picture';
const String _kResumeDone =
    'Successfully extracted. This is an AI-based resume extraction, so please check all the filled fields carefully.';

/// Resume and photo upload/delete flows of the Me tab. Each one picks, calls
/// the store and toasts the outcome.
abstract final class ProfileFileActions {
  static Future<void> uploadResume(
    BuildContext context,
    ProfileData profile,
  ) async {
    final store = context.read<ProfileStore>();
    if (!await confirmResumeUpload(
          context,
          hasResume: profile.resumeName.isNotEmpty,
        ) ||
        !context.mounted) {
      return;
    }
    final file = await pickValidatedFile(context, FileRules.profileResume);
    if (file == null) return;
    final error = await store.uploadResume(file);
    if (context.mounted) showToast(context, error ?? _kResumeDone);
  }

  /// Opens the saved resume in the in-app viewer (web: CDN + resume folder + name).
  static Future<void> viewResume(BuildContext context, ProfileData profile) {
    return DocumentViewerScreen.open(
      context,
      title: 'Resume',
      url: applicantDocumentUrl('$_kResumeFolder${profile.resumeName}'),
    );
  }

  /// Saves the uploaded resume file to the device (web: link to CDN +
  /// resume folder + name).
  static Future<void> downloadResume(
    BuildContext context,
    ProfileData profile,
  ) {
    final url = applicantDocumentUrl('$_kResumeFolder${profile.resumeName}');
    if (url == null) {
      showToast(context, 'Something went wrong. Please try again.');
      return Future.value();
    }
    return runUrlDownload(context, url, fileName: profile.resumeName);
  }

  static Future<void> deleteResume(BuildContext context) async {
    final store = context.read<ProfileStore>();
    if (!await confirmDelete(context, what: 'resume') || !context.mounted) {
      return;
    }
    final error = await store.deleteResume();
    if (context.mounted) showToast(context, error ?? 'Resume deleted');
  }

  static Future<void> changePhoto(
    BuildContext context,
    ProfileData profile,
  ) async {
    final store = context.read<ProfileStore>();
    final hasPhoto =
        profile.profileImage.isNotEmpty &&
        !profile.profileImage.contains(_kDefaultPhotoName);
    final result = await PhotoOptionsSheet.show(
      context,
      profile: profile,
      canRemove: hasPhoto,
      onRemove: store.deletePhoto,
    );
    if (result == null || !context.mounted) return;
    if (result.isRemove) {
      showToast(context, 'Photo deleted');
      return;
    }
    final file = result.file;
    if (file == null) return;
    final error = await store.uploadPhoto(file);
    if (context.mounted) showToast(context, error ?? 'Photo updated');
  }

  /// The intro video: play it, replace it or delete it (web
  /// `professional_profile_video_upload` / `_delete`). MP4 only.
  static Future<void> manageVideo(
    BuildContext context,
    ProfileData profile,
  ) async {
    final store = context.read<ProfileStore>();
    final choice = await ProfileVideoSheet.show(
      context,
      videoName: profile.videoName,
    );
    if (choice == null || !context.mounted) return;
    switch (choice) {
      case ProfileVideoChoice.upload:
        final file = await pickValidatedFile(context, FileRules.profileVideo);
        if (file == null) return;
        final error = await store.uploadVideo(file);
        if (context.mounted) showToast(context, error ?? 'Video uploaded');
      case ProfileVideoChoice.delete:
        if (!await confirmDelete(context, what: 'video') || !context.mounted) {
          return;
        }
        final error = await store.deleteVideo();
        if (context.mounted) showToast(context, error ?? 'Video deleted');
    }
  }
}
