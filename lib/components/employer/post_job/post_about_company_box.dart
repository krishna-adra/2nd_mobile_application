import 'package:flutter/material.dart';

import '../../common/fields/field_requirement.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../validate/employer/create_job_validator.dart';
import 'post_text_area.dart';

const double _kNoteIconSize = 16;
const double _kTintStrength = 0.5;

/// The optional "About your organisation" box. The web shows it only to the
/// accounts on an allow-list, and the board marks it as such.
class PostAboutCompanyBox extends StatelessWidget {
  const PostAboutCompanyBox({
    super.key,
    required this.controller,
    required this.onChanged,
    this.errorText,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primaryTint.withValues(alpha: _kTintStrength),
        borderRadius: AppRadius.controlRadius,
        border: Border.all(color: AppColors.borderStrong),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                AppIcons.postVerifiedUser,
                size: _kNoteIconSize,
                color: AppColors.primaryDark,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Shown only for selected employer accounts',
                  style: AppText.bodySmall.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          PostTextArea(
            controller: controller,
            label: 'About your organisation',
            requirement: FieldRequirement.optional,
            hint: 'Write something about your organisation…',
            maxLength: kAboutCompanyMaxLength,
            minLines: 4,
            errorText: errorText,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
