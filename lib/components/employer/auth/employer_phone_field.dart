import 'package:flutter/material.dart';

import '../../../models/employer/country_dial_code.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/fields/field_frame.dart';
import 'country_code_sheet.dart';
import '../../common/fields/bare_input_decoration.dart';
import '../../../utils/input_formatters.dart';
import '../../common/fields/field_requirement.dart';

const double _kInnerHeight = 50;

/// Phone input of the signup board: a country-code button that opens the
/// country list, a divider and the number itself.
class EmployerPhoneField extends StatefulWidget {
  const EmployerPhoneField({
    super.key,
    required this.controller,
    required this.countries,
    required this.country,
    required this.onCountryChanged,
    this.errorText,
  });

  final TextEditingController controller;
  final List<CountryDialCode> countries;
  final CountryDialCode country;
  final ValueChanged<CountryDialCode> onCountryChanged;
  final String? errorText;

  @override
  State<EmployerPhoneField> createState() => _EmployerPhoneFieldState();
}

class _EmployerPhoneFieldState extends State<EmployerPhoneField> {
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  Future<void> _pickCountry() async {
    final picked = await showCountryCodeSheet(
      context,
      countries: widget.countries,
      selected: widget.country,
    );
    if (picked != null) widget.onCountryChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final valueStyle = AppText.bodyLarge.copyWith(
      fontWeight: FontWeight.w500,
      color: AppColors.heading,
    );
    return FieldFrame(
      label: 'Phone number',
      requirement: FieldRequirement.required,
      errorText: widget.errorText,
      isFocused: _focus.hasFocus,
      child: SizedBox(
        height: _kInnerHeight,
        child: Row(
          children: [
            Semantics(
              button: true,
              label:
                  'Country code, ${widget.country.label} ${widget.country.name}',
              excludeSemantics: true,
              child: InkWell(
                onTap: _pickCountry,
                child: Row(
                  children: [
                    Text(
                      widget.country.label,
                      style: valueStyle.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(width: 2),
                    const Icon(
                      AppIcons.chevronDown,
                      size: 20,
                      color: AppColors.muted,
                    ),
                    const SizedBox(width: 8),
                  ],
                ),
              ),
            ),
            const VerticalDivider(width: 1, color: AppColors.border),
            const SizedBox(width: 14),
            Expanded(
              child: TextField(
                controller: widget.controller,
                focusNode: _focus,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.telephoneNumberNational],
                inputFormatters: const [DigitsOnlyFormatter()],
                style: valueStyle,
                decoration: bareInputDecoration(
                  hintText: 'Enter phone number',
                  hintStyle: valueStyle.copyWith(color: AppColors.faint),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
