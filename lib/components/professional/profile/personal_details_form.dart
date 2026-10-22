import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../json/common/auth_json.dart';
import '../../../json/professional/profile_json.dart';
import '../../../models/professional/profile_data.dart';
import '../../../public/app_icons.dart';
import '../../../store/professional/profile_store.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../utils/toast.dart';
import '../../../validate/professional/profile_validators.dart';
import '../../../validate/common/validators.dart';
import '../../common/buttons/accent_button.dart';
import '../../common/fields/multi_select_field.dart';
import '../../common/fields/app_text_field.dart';
import '../../common/fields/location_field.dart';
import '../../common/fields/select_field.dart';
import '../../../utils/form_error_feedback.dart';
import '../../../utils/input_formatters.dart';
import '../../common/fields/field_requirement.dart';

const int _kMaxYearsDigits = 3;
const int _kMaxCountryCodeLength = 5;

/// Editable personal details (web `handle_update_professional_personal_details`):
/// validates with the web rules, then posts to `/professional_profile_update`.
class PersonalDetailsForm extends StatefulWidget {
  const PersonalDetailsForm({
    super.key,
    required this.profile,
    required this.auth,
    required this.lists,
  });

  final ProfileData profile;
  final AuthJson auth;
  final ProfileJson lists;

  @override
  State<PersonalDetailsForm> createState() => _PersonalDetailsFormState();
}

class _PersonalDetailsFormState extends State<PersonalDetailsForm> {
  late final _code = TextEditingController(text: widget.profile.countryCode);
  late final _phone = TextEditingController(text: widget.profile.contactNumber);
  late final _city = TextEditingController(text: widget.profile.city);
  late final _country = TextEditingController(text: widget.profile.country);
  late final _years = TextEditingController(
    text: widget.profile.yearsOfExperience == 0
        ? ''
        : '${widget.profile.yearsOfExperience}',
  );
  late Option? _relocate = widget.auth.willingToRelocate
      .where((o) => o.label == widget.profile.willingToRelocate)
      .firstOrNull;
  late Option? _workplace = widget.auth.locationPreferences
      .where((o) => o.label == widget.profile.locationPreference)
      .firstOrNull;
  late Option? _gender = widget.auth.genders
      .where((o) => o.label == widget.profile.gender)
      .firstOrNull;
  late List<Option> _jobTypes = widget.lists.pickJobTypes(
    widget.auth.jobTypes,
    widget.profile.jobType,
  );
  late List<Option> _sectors = widget.lists.pickByTokens(
    widget.auth.sectors,
    widget.profile.sector,
  );
  late List<Option> _industries = widget.lists.pickByTokens(
    widget.auth.industries,
    widget.profile.industrySector,
  );
  late List<Option> _functions = widget.lists.pickByTokens(
    widget.auth.functionalSpecializations,
    widget.profile.functionalSpecification,
  );
  final _scroll = ScrollController();
  FormErrors _errors = const {};

  @override
  void dispose() {
    _scroll.dispose();
    for (final c in [_code, _phone, _city, _country, _years]) {
      c.dispose();
    }
    super.dispose();
  }

  String _join(List<Option> options) => options.map((o) => o.label).join(',');

  Map<String, dynamic> _payload() => {
    'email_id': widget.profile.email,
    'contact_number': _phone.text.trim(),
    'country_code': _code.text.trim(),
    'city': _city.text.trim(),
    'country': _country.text.trim(),
    'location': [
      _city.text.trim(),
      _country.text.trim(),
    ].where((p) => p.isNotEmpty).join(', '),
    'years_of_experience': _years.text.trim(),
    'gender': _gender?.label ?? '',
    'mode_of_communication': widget.profile.modeOfCommunication,
    'job_type': widget.lists.jobTypePayload(_jobTypes),
    'sector': _join(_sectors),
    'industry_sector': _join(_industries),
    'location_preference': _workplace?.label ?? '',
    'functional_specification': _join(_functions),
    'willing_to_relocate': _relocate?.label ?? '',
  };

  Future<void> _save() async {
    final payload = _payload();
    final errors = validatePersonalDetails(
      emailId: payload['email_id'] as String,
      contactNumber: payload['contact_number'] as String,
      countryCode: payload['country_code'] as String,
      city: payload['city'] as String,
      country: payload['country'] as String,
      yearsOfExperience: payload['years_of_experience'] as String,
      willingToRelocate: payload['willing_to_relocate'] as String,
      jobType: payload['job_type'] as String,
      sector: payload['sector'] as String,
      industrySector: payload['industry_sector'] as String,
      locationPreference: payload['location_preference'] as String,
      functionalSpecification: payload['functional_specification'] as String,
    );
    setState(() => _errors = errors);
    if (errors.isNotEmpty) return showFormErrors(context, _scroll);
    final error = await context.read<ProfileStore>().savePersonalDetails(
      payload,
    );
    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context);
    } else {
      showToast(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final saving = context.select<ProfileStore, bool>((s) => s.isSaving);
    const gap = SizedBox(height: AppSpacing.sm);
    return ListView(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        AppSpacing.md,
        AppSpacing.gutter,
        AppSpacing.xl,
      ),
      children: [
        AppTextField(
          controller: _code,
          label: 'Country code',
          requirement: FieldRequirement.required,
          hint: '+91',
          keyboardType: TextInputType.phone,
          inputFormatters: const [
            PhoneCharactersFormatter(maxLength: _kMaxCountryCodeLength),
          ],
          errorText: _errors['country_code'],
        ),
        gap,
        AppTextField(
          controller: _phone,
          label: 'Phone',
          requirement: FieldRequirement.required,
          hint: 'Phone number',
          keyboardType: TextInputType.phone,
          inputFormatters: const [DigitsOnlyFormatter()],
          errorText: _errors['contact_number'],
        ),
        gap,
        LocationField(
          label: 'City',
          requirement: FieldRequirement.required,
          hint: 'City',
          value: _city.text,
          errorText: _errors['city'],
          onSelected: (place) => setState(() {
            _city.text = place.city;
            if (place.country.isNotEmpty) _country.text = place.country;
          }),
        ),
        gap,
        AppTextField(
          controller: _country,
          label: 'Country',
          requirement: FieldRequirement.required,
          hint: 'Country',
          errorText: _errors['country'],
        ),
        gap,
        AppTextField(
          controller: _years,
          label: 'Years of experience',
          requirement: FieldRequirement.required,
          hint: 'Enter in years',
          keyboardType: TextInputType.number,
          inputFormatters: const [
            DigitsOnlyFormatter(maxLength: _kMaxYearsDigits),
          ],
          errorText: _errors['years_of_experience'],
        ),
        gap,
        SelectField(
          label: 'Willing to relocate',
          requirement: FieldRequirement.required,
          options: widget.auth.willingToRelocate,
          value: _relocate,
          onChanged: (v) => setState(() => _relocate = v),
          errorText: _errors['willing_to_relocate'],
        ),
        gap,
        MultiSelectField(
          label: 'Role type',
          requirement: FieldRequirement.required,
          options: widget.auth.jobTypes,
          selected: _jobTypes,
          onChanged: (v) => setState(() => _jobTypes = v),
          errorText: _errors['job_type'],
        ),
        gap,
        MultiSelectField(
          label: 'Company type',
          requirement: FieldRequirement.required,
          options: widget.auth.sectors,
          selected: _sectors,
          onChanged: (v) => setState(() => _sectors = v),
          errorText: _errors['sector'],
        ),
        gap,
        MultiSelectField(
          label: 'Industry',
          requirement: FieldRequirement.required,
          options: widget.auth.industries,
          selected: _industries,
          onChanged: (v) => setState(() => _industries = v),
          errorText: _errors['industry_sector'],
        ),
        gap,
        SelectField(
          label: 'Workplace',
          requirement: FieldRequirement.required,
          options: widget.auth.locationPreferences,
          value: _workplace,
          onChanged: (v) => setState(() => _workplace = v),
          errorText: _errors['location_preference'],
        ),
        gap,
        MultiSelectField(
          label: 'Functional area',
          requirement: FieldRequirement.required,
          options: widget.auth.functionalSpecializations,
          selected: _functions,
          onChanged: (v) => setState(() => _functions = v),
          errorText: _errors['functional_specification'],
        ),
        gap,
        SelectField(
          label: 'Gender',
          requirement: FieldRequirement.optional,
          options: widget.auth.genders,
          value: _gender,
          onChanged: (v) => setState(() => _gender = v),
        ),
        const SizedBox(height: AppSpacing.lg),
        AccentButton(
          label: 'Save',
          icon: AppIcons.check,
          isLoading: saving,
          onPressed: _save,
        ),
      ],
    );
  }
}
