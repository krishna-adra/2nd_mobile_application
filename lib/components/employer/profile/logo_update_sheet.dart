import 'dart:io' show File;

import 'package:flutter/material.dart';

import '../../../models/common/picked_document.dart';
import '../../../models/employer/employer_org_profile.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../utils/pick_camera_photo.dart';
import '../../../utils/pick_file.dart';
import '../../../validate/common/file_rules.dart';
import '../common/employer_footer_buttons.dart';
import '../common/employer_sheet.dart';
import 'org_logo_card.dart';

const double _kTopGap = 130;
const double _kPreviewSize = 200;
const double _kPreviewRadius = 28;
const double _kSourceHeight = 56;

/// What the user decided in [LogoUpdateSheet]: save [file] as the new logo,
/// or remove the current one.
typedef LogoResult = ({bool isRemove, PickedDocument? file});

/// "Update logo" sheet (board App-Emp-LogoUpdate): a square preview, Gallery
/// picker (device chooser) plus Camera (device camera; no crop package), "Remove logo" when one is set, and Cancel / Save logo.
class LogoUpdateSheet extends StatefulWidget {
  const LogoUpdateSheet({super.key, required this.profile});

  final EmployerOrgProfile profile;

  static Future<LogoResult?> show(
    BuildContext context,
    EmployerOrgProfile profile,
  ) {
    return EmployerSheet.show<LogoResult>(
      context,
      topGap: _kTopGap,
      builder: (_) => LogoUpdateSheet(profile: profile),
    );
  }

  @override
  State<LogoUpdateSheet> createState() => _LogoUpdateSheetState();
}

class _LogoUpdateSheetState extends State<LogoUpdateSheet> {
  PickedDocument? _picked;

  Future<void> _pickGallery() async {
    final file = await pickGalleryPhoto(context, FileRules.profileImage);
    if (file != null && mounted) setState(() => _picked = file);
  }

  Future<void> _capture() async {
    final file = await pickCameraPhoto(context, FileRules.profileImage);
    if (file != null && mounted) setState(() => _picked = file);
  }

  @override
  Widget build(BuildContext context) {
    final picked = _picked;
    return EmployerSheet(
      title: 'Update logo',
      isFullHeight: true,
      footer: EmployerFooterButtons(
        primaryLabel: 'Save logo',
        onPrimary: picked == null
            ? null
            : () => Navigator.pop(context, (isRemove: false, file: picked)),
      ),
      child: SingleChildScrollView(
        child: Column(
          children: [
            _Preview(profile: widget.profile, picked: picked),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Use a square image in PNG, JPG, JPEG or HEIC.',
              textAlign: TextAlign.center,
              style: AppText.bodyMedium.copyWith(fontSize: 12, height: 1.5),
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
            if (widget.profile.hasLogo) ...[
              const SizedBox(height: AppSpacing.md),
              TextButton.icon(
                onPressed: () =>
                    Navigator.pop(context, (isRemove: true, file: null)),
                icon: const Icon(AppIcons.delete, size: 20),
                label: Text(
                  'Remove logo',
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
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview({required this.profile, required this.picked});

  final EmployerOrgProfile profile;
  final PickedDocument? picked;

  Widget _content() {
    final file = picked;
    if (file?.bytes != null) {
      return Image.memory(
        file!.bytes!,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
      );
    }
    if (file?.path != null) {
      return Image.file(
        File(file!.path!),
        fit: BoxFit.cover,
        excludeFromSemantics: true,
      );
    }
    return OrgLogoTile(profile: profile, size: _kPreviewSize);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: 'Logo preview',
      child: Container(
        width: _kPreviewSize,
        height: _kPreviewSize,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.primaryTint,
          borderRadius: BorderRadius.circular(_kPreviewRadius),
          border: Border.all(color: AppColors.primary, width: 3),
        ),
        child: _content(),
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
        side: const BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
      ),
    );
  }
}
