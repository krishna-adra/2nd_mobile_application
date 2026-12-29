import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../components/auth/location_mismatch_dialog.dart';
import '../../components/common/buttons/accent_button.dart';
import '../../components/common/fields/app_text_field.dart';
import '../../components/common/fields/location_field.dart';
import '../../components/common/fields/select_field.dart';
import '../../components/common/layout/auth_scaffold.dart';
import '../../components/common/layout/screen_heading.dart';
import '../../components/auth/step_progress_bar.dart';
import '../../json/common/auth_json.dart';
import '../../models/common/place_pick.dart';
import '../../store/common/signup_store.dart';
import '../../stylesheet/app_spacing.dart';
import '../../utils/toast.dart';
import '../../validate/common/phone_location.dart';
import '../../validate/common/validators.dart';
import '../common/app_routes.dart';
import '../../utils/input_formatters.dart';
import '../../components/common/fields/field_requirement.dart';

const double _kFieldGap = 14;
const double _kHeadingGap = 20;

final RegExp _phonePattern = RegExp(r'^\+?(\d{1,3})[\s-]*(.*)$');

/// Signup step 2: name, gender, city and phone (web "About You").
class SignupAboutScreen extends StatefulWidget {
  const SignupAboutScreen({super.key, required this.genders});

  final List<Option> genders;

  @override
  State<SignupAboutScreen> createState() => _SignupAboutScreenState();
}

class _SignupAboutScreenState extends State<SignupAboutScreen> {
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _phone = TextEditingController();
  Option? _gender;
  PlacePick? _place;
  FormErrors _errors = const {};

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    _phone.dispose();
    super.dispose();
  }

  /// Keys of the web's `about_you` post: `location` is "City, Country" and
  /// `city`, `country` and `city_from_dropdown` come with it; leading zeros are
  /// stripped from the phone number.
  Map<String, dynamic> _payload() {
    final match = _phonePattern.firstMatch(_phone.text.trim());
    final city = _place?.city.trim() ?? '';
    final country = _place?.country ?? '';
    return {
      'first_name': _first.text.trim(),
      'last_name': _last.text.trim(),
      'gender': _gender?.label ?? '',
      'location': [city, country].where((p) => p.isNotEmpty).join(', '),
      'city': city,
      'country': country,
      'city_from_dropdown': _place != null,
      'country_code': '+${match?.group(1) ?? ''}',
      'contact_number': (match?.group(2) ?? '')
          .replaceAll(RegExp(r'\D'), '')
          .replaceFirst(RegExp(r'^0+'), ''),
    };
  }

  Future<void> _submit() async {
    final payload = _payload();
    final errors = validateAboutYou(
      firstName: _first.text,
      lastName: _last.text,
      location: _place?.city ?? '',
      phone: payload['contact_number'] as String,
    );
    setState(() => _errors = errors);
    if (errors.isNotEmpty) return;

    // Web: confirm when the phone's country differs from the chosen city's.
    final codes = await loadDialCodes();
    if (!mounted) return;
    final mismatch = phoneLocationMismatch(
      country: payload['country'] as String,
      countryCode: payload['country_code'] as String,
      codes: codes,
    );
    if (mismatch && !await LocationMismatchDialog.show(context)) return;
    if (!mounted) return;

    final store = context.read<SignupStore>();
    final ok = await store.submitAboutYou(payload);
    if (!mounted) return;
    if (ok) {
      await Navigator.pushNamed(context, AppRoutes.signupStory);
    } else {
      showToast(
        context,
        store.error ?? 'Saving your details failed. Please try again.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.select<SignupStore, bool>((s) => s.isBusy);
    return AuthScaffold(
      topSpacing: AppSpacing.lg,
      trailing: const StepProgressBar(step: 2),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ScreenHeading(
            title: 'Tell us\nabout you',
            subtitle: 'This helps us match you with the right roles.',
          ),
          const SizedBox(height: _kHeadingGap),
          AppTextField(
            controller: _first,
            label: 'First name',
            requirement: FieldRequirement.required,
            hint: 'e.g. Anita',
            autofillHints: const [AutofillHints.givenName],
            errorText: _errors['first_name'],
          ),
          const SizedBox(height: _kFieldGap),
          AppTextField(
            controller: _last,
            label: 'Last name',
            requirement: FieldRequirement.required,
            hint: 'e.g. Rao',
            autofillHints: const [AutofillHints.familyName],
            errorText: _errors['last_name'],
          ),
          const SizedBox(height: _kFieldGap),
          SelectField(
            label: 'Gender',
            requirement: FieldRequirement.optional,
            options: widget.genders,
            value: _gender,
            onChanged: (v) => setState(() => _gender = v),
          ),
          const SizedBox(height: _kFieldGap),
          LocationField(
            label: 'Location',
            requirement: FieldRequirement.required,
            hint: 'City, country',
            value: _place?.city,
            errorText: _errors['location'],
            onSelected: (place) => setState(() => _place = place),
          ),
          const SizedBox(height: _kFieldGap),
          AppTextField(
            controller: _phone,
            label: 'Mobile',
            requirement: FieldRequirement.required,
            hint: '+91 98765 43210',
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.telephoneNumber],
            inputFormatters: const [PhoneCharactersFormatter()],
            errorText: _errors['contact_number'],
          ),
        ],
      ),
      bottom: AccentButton(
        label: 'Continue',
        onPressed: _submit,
        isLoading: busy,
      ),
    );
  }
}
