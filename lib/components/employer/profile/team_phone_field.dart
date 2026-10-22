import 'package:flutter/material.dart';

import '../../../json/employer/pool_profile_json.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../common/employer_sheet.dart';
import '../../common/fields/bare_input_decoration.dart';
import '../../../utils/input_formatters.dart';
import '../../common/fields/field_label.dart';
import '../../common/fields/field_requirement.dart';

const double _kBoxHeight = 52;
const double _kCodeWidth = 96;
const int _kMaxPhoneDigits = 15;

/// "Phone number" input of the team form: a country-code box that opens a
/// list of dial codes, and the number box beside it. [errorText] is shown
/// under both.
class TeamPhoneField extends StatelessWidget {
  const TeamPhoneField({
    super.key,
    required this.codes,
    required this.code,
    required this.controller,
    required this.onCodeChanged,
    this.errorText,
  });

  final List<DialCode> codes;

  /// Selected dial code without the plus sign, empty for none.
  final String code;
  final TextEditingController controller;
  final ValueChanged<String> onCodeChanged;
  final String? errorText;

  Future<void> _pickCode(BuildContext context) async {
    final picked = await EmployerSheet.show<DialCode>(
      context,
      builder: (_) => _CodeList(codes: codes, selected: code),
    );
    if (picked != null) onCodeChanged(picked.code);
  }

  @override
  Widget build(BuildContext context) {
    final borderColor = errorText == null ? AppColors.border : AppColors.error;
    final valueStyle = AppText.bodyLarge.copyWith(
      fontWeight: FontWeight.w500,
      color: AppColors.heading,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FieldLabel(
          label: 'Phone number',
          requirement: FieldRequirement.required,
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Semantics(
              button: true,
              label:
                  'Country code, ${code.isEmpty ? 'not selected' : '+$code'}',
              excludeSemantics: true,
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.field),
                onTap: () => _pickCode(context),
                child: Container(
                  width: _kCodeWidth,
                  height: _kBoxHeight,
                  padding: const EdgeInsets.only(
                    left: 14,
                    right: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(AppRadius.field),
                    border: Border.all(color: borderColor),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          code.isEmpty ? '+' : '+$code',
                          style: valueStyle,
                        ),
                      ),
                      const Icon(
                        AppIcons.chevronDown,
                        size: 22,
                        color: AppColors.muted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Container(
                height: _kBoxHeight,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                alignment: Alignment.centerLeft,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(AppRadius.field),
                  border: Border.all(color: borderColor),
                ),
                child: TextField(
                  controller: controller,
                  keyboardType: TextInputType.phone,
                  autofillHints: const [AutofillHints.telephoneNumberNational],
                  inputFormatters: const [
                    DigitsOnlyFormatter(maxLength: _kMaxPhoneDigits),
                  ],
                  textInputAction: TextInputAction.next,
                  style: valueStyle,
                  decoration: bareInputDecoration(
                    hintText: 'Enter phone number',
                    hintStyle: valueStyle.copyWith(color: AppColors.faint),
                  ),
                ),
              ),
            ),
          ],
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              errorText!,
              style: AppText.bodySmall.copyWith(color: AppColors.error),
            ),
          ),
      ],
    );
  }
}

class _CodeList extends StatelessWidget {
  const _CodeList({required this.codes, required this.selected});

  final List<DialCode> codes;
  final String selected;

  @override
  Widget build(BuildContext context) {
    return EmployerSheet(
      title: 'Country code',
      child: ListView(
        shrinkWrap: true,
        children: [
          for (final c in codes)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                '${c.country} (+${c.code})',
                style: AppText.bodyLarge,
              ),
              trailing: c.code == selected
                  ? const Icon(AppIcons.check, color: AppColors.action)
                  : null,
              onTap: () => Navigator.pop(context, c),
            ),
        ],
      ),
    );
  }
}
