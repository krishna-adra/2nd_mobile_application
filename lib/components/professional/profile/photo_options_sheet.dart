import 'package:flutter/material.dart';

import '../../../models/common/picked_document.dart';
import '../../../models/professional/profile_data.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../utils/pick_camera_photo.dart';
import '../../../utils/pick_file.dart';
import '../../../utils/toast.dart';
import '../../../validate/common/file_rules.dart';
import 'photo_preview.dart';

const double _kTopGap = 130;
const double _kSourceHeight = 56;
const double _kFooterHeight = 60;
const double _kCancelWidth = 120;

/// What the user decided in [PhotoOptionsSheet]: save [file] as the new photo,
/// or remove the current one.
typedef PhotoResult = ({bool isRemove, PickedDocument? file});

/// "Update profile photo" sheet (App-PhotoUpdate board): a round preview, the
/// Gallery picker, Camera (opens the device camera), "Remove photo" for users
/// who have one, and Cancel / Save photo. When [onRemove] is given the sheet
/// runs it itself, spinning on the Remove button, and closes on success.
class PhotoOptionsSheet extends StatefulWidget {
  const PhotoOptionsSheet({
    super.key,
    required this.profile,
    required this.canRemove,
    this.onRemove,
  });

  final ProfileData profile;
  final bool canRemove;

  /// Deletes the current photo; resolves to an error message or null.
  final Future<String?> Function()? onRemove;

  static Future<PhotoResult?> show(
    BuildContext context, {
    required ProfileData profile,
    required bool canRemove,
    Future<String?> Function()? onRemove,
  }) {
    return showModalBottomSheet<PhotoResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: false,
      constraints: BoxConstraints.tightFor(
        height: MediaQuery.sizeOf(context).height - _kTopGap,
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheet),
        ),
      ),
      builder: (_) => PhotoOptionsSheet(
        profile: profile,
        canRemove: canRemove,
        onRemove: onRemove,
      ),
    );
  }

  @override
  State<PhotoOptionsSheet> createState() => _PhotoOptionsSheetState();
}

class _PhotoOptionsSheetState extends State<PhotoOptionsSheet> {
  PickedDocument? _picked;
  bool _removing = false;

  Future<void> _pickGallery() async {
    final file = await pickGalleryPhoto(context, FileRules.profileImage);
    if (file != null && mounted) setState(() => _picked = file);
  }

  Future<void> _capture() async {
    final file = await pickCameraPhoto(context, FileRules.profileImage);
    if (file != null && mounted) setState(() => _picked = file);
  }

  void _save() => Navigator.pop(context, (isRemove: false, file: _picked));

  Future<void> _remove() async {
    final delete = widget.onRemove;
    if (delete == null) {
      return Navigator.pop(context, (isRemove: true, file: null));
    }
    if (_removing) return;
    setState(() => _removing = true);
    final error = await delete();
    if (!mounted) return;
    setState(() => _removing = false);
    if (error == null) {
      Navigator.pop(context, (isRemove: true, file: null));
    } else {
      showToast(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        0,
      ),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 5,
            decoration: BoxDecoration(
              color: AppColors.borderStrong,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 14, bottom: AppSpacing.sm),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      'Update profile photo',
                      style: AppText.titleLarge.copyWith(letterSpacing: -0.3),
                    ),
                  ),
                ),
                Transform.translate(
                  offset: const Offset(10, 0),
                  child: IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.pop(context),
                    constraints: const BoxConstraints.tightFor(
                      width: 44,
                      height: 44,
                    ),
                    icon: const Icon(
                      AppIcons.close,
                      size: 22,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  PhotoPreview(profile: widget.profile, picked: _picked),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Use a clear photo of your face in PNG, JPG, JPEG or HEIC.',
                    textAlign: TextAlign.center,
                    style: AppText.bodyMedium.copyWith(
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: _SourceButton(
                          icon: AppIcons.camera,
                          label: 'Camera',
                          onPressed: _capture,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: _SourceButton(
                          icon: AppIcons.gallery,
                          label: 'Gallery',
                          onPressed: _pickGallery,
                        ),
                      ),
                    ],
                  ),
                  if (widget.canRemove) ...[
                    const SizedBox(height: AppSpacing.md),
                    TextButton.icon(
                      onPressed: _removing ? null : _remove,
                      icon: _removing
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: AppColors.error,
                              ),
                            )
                          : const Icon(AppIcons.delete, size: 20),
                      label: Text(
                        _removing ? 'Deleting' : 'Remove photo',
                        style: AppText.bodyMedium.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.error,
                        ),
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.error,
                        minimumSize: const Size(0, 44),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          DecoratedBox(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Padding(
              padding: const EdgeInsets.only(top: 14, bottom: 30),
              child: Row(
                children: [
                  SizedBox(
                    width: _kCancelWidth,
                    child: _FooterButton(
                      label: 'Cancel',
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _FooterButton(
                      label: 'Save photo',
                      onPressed: _picked == null ? null : _save,
                      isPrimary: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SourceButton extends StatelessWidget {
  const _SourceButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 20),
      label: Text(
        label,
        style: AppText.bodyLarge.copyWith(fontWeight: FontWeight.w700),
      ),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(_kSourceHeight),
        foregroundColor: AppColors.ink,
        side: const BorderSide(color: AppColors.borderStrong),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
      ),
    );
  }
}

class _FooterButton extends StatelessWidget {
  const _FooterButton({
    required this.label,
    required this.onPressed,
    this.isPrimary = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius);
    const size = Size.fromHeight(_kFooterHeight);
    if (isPrimary) {
      return FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          minimumSize: size,
          backgroundColor: AppColors.action,
          shape: shape,
        ),
        child: Text(label, style: AppText.button),
      );
    }
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: size,
        foregroundColor: AppColors.ink,
        side: const BorderSide(color: AppColors.borderStrong),
        shape: shape,
      ),
      child: Text(
        label,
        style: AppText.bodyLarge.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}
