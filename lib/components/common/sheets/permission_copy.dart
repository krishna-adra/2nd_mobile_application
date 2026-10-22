import 'package:flutter/widgets.dart';

import '../../../public/app_icons.dart';

/// What the permission explainer says for one permission.
class PermissionCopy {
  const PermissionCopy({
    required this.icon,
    required this.title,
    required this.why,
    required this.blockedWhy,
    required this.allowLabel,
    required this.deniedToast,
  });

  final IconData icon;
  final String title;

  /// Why the app needs it, shown before the OS dialog.
  final String why;

  /// Shown when the OS will not ask again; the button opens settings.
  final String blockedWhy;
  final String allowLabel;

  /// Toast after the user refused the OS dialog.
  final String deniedToast;

  static const notification = PermissionCopy(
    icon: AppIcons.notifications,
    title: 'Stay in the loop',
    why: 'Get a heads-up about new job matches, application updates and upcoming events. You can change this any time in your phone settings.',
    blockedWhy: 'Notifications are turned off for 2nd Careers. Open settings to turn them on and hear about job matches and application updates.',
    allowLabel: 'Allow notifications',
    deniedToast:
        'Notifications stay off. You can turn them on any time from the menu.',
  );

  static const camera = PermissionCopy(
    icon: AppIcons.camera,
    title: 'Allow camera access',
    why: 'We use your camera only to take a photo for your profile picture or logo. Nothing is captured until you press the shutter.',
    blockedWhy: 'Camera access is turned off for 2nd Careers. Open settings and allow the camera to take a photo.',
    allowLabel: 'Allow camera',
    deniedToast: 'Camera access is off. You can still choose a photo from your gallery or files.',
  );

  static const photos = PermissionCopy(
    icon: AppIcons.gallery,
    title: 'Allow photo access',
    why: 'We use your photos only to let you choose a picture for your profile or logo. Nothing is read until you pick one.',
    blockedWhy: 'Photo access is turned off for 2nd Careers. Open settings and allow photos to choose a picture for your profile or logo.',
    allowLabel: 'Allow photo access',
    deniedToast: 'Photo access is off. Allow it to choose a photo.',
  );

  static const files = PermissionCopy(
    icon: AppIcons.folderOpen,
    title: 'Allow file access',
    why: 'We use your files only to attach the document you choose, such as a resume or cover letter. Nothing is read until you pick one.',
    blockedWhy: 'File access is turned off for 2nd Careers. Open settings and allow it to attach a document.',
    allowLabel: 'Allow file access',
    deniedToast: 'File access is off. Allow it to choose a file.',
  );

  static const downloads = PermissionCopy(
    icon: AppIcons.download,
    title: 'Allow saving files',
    why: 'We save the file you download, such as a job list in Excel, to your Downloads folder. Nothing else on your phone is read.',
    blockedWhy: 'Storage access is turned off for 2nd Careers. Open settings and allow it to save downloads to your phone.',
    allowLabel: 'Allow saving',
    deniedToast: 'The file was not saved. Allow storage access to download it.',
  );
}
