import 'package:flutter/material.dart';

import '../../../json/common/auth_json.dart';
import '../../../json/employer/employer_auth_json.dart';
import '../../../models/common/place_pick.dart';
import '../../../models/employer/country_dial_code.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../validate/common/validators.dart';
import '../../../validate/employer/employer_signup_validator.dart';
import '../../common/buttons/accent_button.dart';
import '../../common/fields/app_text_field.dart';
import '../../common/fields/location_field.dart';
import '../../common/fields/select_field.dart';
import 'employer_phone_field.dart';
import '../../common/fields/field_requirement.dart';

const double _kFieldGap = 14;
const String _kDefaultCountryIso = 'in';

/// What the employer typed in the details form once it passed validation.
typedef EmployerDetailsInput = ({
  String firstName,
  String lastName,
  String designation,
  String industry,
  String organizationType,
  String website,
  String city,
  String country,
  String dialCode,
  String countryIso,
  String phone,
});

/// The fields of employer signup step 2 with the web's validation. Calls
/// [onSubmit] with the values when every field passes.
class EmployerDetailsForm extends StatefulWidget {
  const EmployerDetailsForm({
    super.key,
    required this.data,
    required this.isBusy,
    required this.onSubmit,
  });

  final EmployerAuthJson data;
  final bool isBusy;
  final ValueChanged<EmployerDetailsInput> onSubmit;

  @override
  State<EmployerDetailsForm> createState() => _EmployerDetailsFormState();
}

class _EmployerDetailsFormState extends State<EmployerDetailsForm> {
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _designation = TextEditingController();
  final _website = TextEditingController();
  final _phone = TextEditingController();
  Option? _industry;
  Option? _organizationType;
  PlacePick? _place;
  CountryDialCode? _country;
  FormErrors _errors = const {};

  @override
  void dispose() {
    for (final controller in [_first, _last, _designation, _website, _phone]) {
      controller.dispose();
    }
    super.dispose();
  }

  CountryDialCode get _selectedCountry =>
      _country ??
      widget.data.countryCodes.firstWhere(
        (c) => c.iso == _kDefaultCountryIso,
        orElse: () => widget.data.countryCodes.first,
      );

  void _submit() {
    final city = _place?.city.trim() ?? '';
    final errors = validateEmployerDetails(
      firstName: _first.text,
      lastName: _last.text,
      designation: _designation.text,
      industry: _industry?.label,
      organizationType: _organizationType?.label,
      website: _website.text,
      location: city,
      phone: _phone.text,
    );
    setState(() => _errors = errors);
    if (errors.isNotEmpty) return;
    final country = _selectedCountry;
    widget.onSubmit((
      firstName: _first.text.trim(),
      lastName: _last.text.trim(),
      designation: _designation.text.trim(),
      industry: _industry!.label,
      organizationType: _organizationType!.label,
      website: _website.text.trim(),
      city: city,
      country: _place?.country ?? '',
      dialCode: country.dial,
      countryIso: country.iso,
      phone: _phone.text,
    ));
  }

  void _handleIndustryChanged(Option? value) =>
      setState(() => _industry = value);

  void _handleOrganizationTypeChanged(Option? value) =>
      setState(() => _organizationType = value);

  void _handlePlaceSelected(PlacePick place) => setState(() => _place = place);

  void _handleCountryChanged(CountryDialCode value) =>
      setState(() => _country = value);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AppTextField(
                controller: _first,
                label: 'First name',
                requirement: FieldRequirement.required,
                hint: 'First name',
                autofillHints: const [AutofillHints.givenName],
                errorText: _errors['first_name'],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: AppTextField(
                controller: _last,
                label: 'Last name',
                requirement: FieldRequirement.required,
                hint: 'Last name',
                autofillHints: const [AutofillHints.familyName],
                errorText: _errors['last_name'],
              ),
            ),
          ],
        ),
        const SizedBox(height: _kFieldGap),
        AppTextField(
          controller: _designation,
          label: 'Designation',
          requirement: FieldRequirement.required,
          hint: 'Tell us more about your role!',
          autofillHints: const [AutofillHints.jobTitle],
          errorText: _errors['designation'],
        ),
        const SizedBox(height: _kFieldGap),
        SelectField(
          label: 'Industry',
          requirement: FieldRequirement.required,
          hint: 'Select your industry',
          options: widget.data.industries,
          value: _industry,
          onChanged: _handleIndustryChanged,
          errorText: _errors['industry'],
        ),
        const SizedBox(height: _kFieldGap),
        SelectField(
          label: 'Organisation type',
          requirement: FieldRequirement.required,
          hint: 'Select your organisation',
          options: widget.data.organizationTypes,
          value: _organizationType,
          onChanged: _handleOrganizationTypeChanged,
          errorText: _errors['organization_type'],
        ),
        const SizedBox(height: _kFieldGap),
        AppTextField(
          controller: _website,
          label: 'Website',
          requirement: FieldRequirement.required,
          hint: 'URL',
          keyboardType: TextInputType.url,
          autofillHints: const [AutofillHints.url],
          errorText: _errors['website'],
        ),
        const SizedBox(height: _kFieldGap),
        LocationField(
          label: 'City',
          requirement: FieldRequirement.required,
          hint: 'Search your city',
          value: _place?.city,
          errorText: _errors['location'],
          onSelected: _handlePlaceSelected,
        ),
        const SizedBox(height: _kFieldGap),
        EmployerPhoneField(
          controller: _phone,
          countries: widget.data.countryCodes,
          country: _selectedCountry,
          onCountryChanged: _handleCountryChanged,
          errorText: _errors['contact_number'],
        ),
        const SizedBox(height: AppSpacing.md),
        AccentButton(
          label: 'Continue',
          loadingLabel: 'Saving…',
          onPressed: _submit,
          isLoading: widget.isBusy,
        ),
      ],
    );
  }
}
