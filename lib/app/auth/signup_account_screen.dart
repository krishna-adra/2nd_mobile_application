import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../components/auth/auth_footer_link.dart';
import '../../components/common/buttons/accent_button.dart';
import '../../components/common/buttons/social_sign_in_row.dart';
import '../../components/common/fields/app_text_field.dart';
import '../../components/auth/labeled_checkbox.dart';
import '../../components/common/layout/auth_scaffold.dart';
import '../../components/common/layout/screen_heading.dart';
import '../../components/auth/step_progress_bar.dart';
import '../../components/common/inline_link.dart';
import '../../config/app_config.dart';
import '../../store/common/signup_store.dart';
import '../../utils/external_link.dart';
import '../../utils/toast.dart';
import '../../validate/common/validators.dart';
import '../common/app_routes.dart';
import '../../stylesheet/app_colors.dart';
import '../../stylesheet/app_spacing.dart';
import '../../stylesheet/app_text.dart';
import '../../components/common/fields/field_requirement.dart';

const double _kSectionGap = 18;
const double _kFieldGap = 16;
const double _kButtonHeight = 56;

/// Signup step 1: email, password, consents.
class SignupAccountScreen extends StatefulWidget {
  const SignupAccountScreen({super.key});

  @override
  State<SignupAccountScreen> createState() => _SignupAccountScreenState();
}

class _SignupAccountScreenState extends State<SignupAccountScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _terms = false;
  bool _age = false;
  bool _searchAuthorization = false;
  FormErrors _errors = const {};
  int _formEpoch = 0;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  /// Back from a later step: the form starts empty, like a fresh page.
  void _resetForm() {
    _email.clear();
    _password.clear();
    _confirm.clear();
    TextInput.finishAutofillContext(shouldSave: false);
    setState(() {
      _terms = _age = _searchAuthorization = false;
      _errors = const {};
      _formEpoch++;
    });
  }

  Future<void> _submit() async {
    final errors = validateNewUserSignup(
      email: _email.text,
      password: _password.text,
      confirm: _confirm.text,
      isManual: true,
      acceptedTerms: _terms,
      ageVerified: _age,
    );
    setState(() => _errors = errors);
    if (errors.isNotEmpty) return;

    final store = context.read<SignupStore>();
    final ok = await store.submitAccount(
      email: _email.text.trim(),
      password: _password.text,
      searchAuthorization: _searchAuthorization,
    );
    if (!mounted) return;
    if (ok) {
      await Navigator.pushNamed(context, AppRoutes.signupAbout);
      if (mounted) _resetForm();
    } else {
      showToast(context, store.error ?? 'Signup failed. Please try again.');
    }
  }

  void _handleSocial(String provider) =>
      showToast(context, '$provider sign up is not available in the app yet');

  void _openTerms() => openUrl(context, AppConfig.termsUrl);

  void _openPrivacy() => openUrl(context, AppConfig.privacyUrl);

  @override
  Widget build(BuildContext context) {
    final busy = context.select<SignupStore, bool>((s) => s.isBusy);
    final linkStyle = AppText.bodyMedium.copyWith(
      fontSize: 13,
      fontWeight: FontWeight.w700,
      color: AppColors.action,
    );
    return AuthScaffold(
      topSpacing: AppSpacing.lg,
      trailing: const StepProgressBar(step: 1),
      body: AutofillGroup(
        key: ValueKey(_formEpoch),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ScreenHeading(
              title: 'Create your\naccount',
              subtitle: 'We’ll use your email to send you important updates.',
            ),
            const SizedBox(height: _kSectionGap),
            AppTextField(
              controller: _email,
              label: 'Email address',
              requirement: FieldRequirement.required,
              hint: 'name@example.com',
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              errorText: _errors['email_id'],
            ),
            const SizedBox(height: _kFieldGap),
            AppTextField(
              controller: _password,
              label: 'Set password',
              requirement: FieldRequirement.required,
              hint: 'Enter your password here',
              isPassword: true,
              autofillHints: const [AutofillHints.newPassword],
              errorText: _errors['password'],
            ),
            const SizedBox(height: _kFieldGap),
            AppTextField(
              controller: _confirm,
              label: 'Confirm password',
              requirement: FieldRequirement.required,
              hint: 'Enter your password again',
              isPassword: true,
              textInputAction: TextInputAction.done,
              errorText: _errors['confirm_password'],
            ),
            const SizedBox(height: AppSpacing.sm),
            LabeledCheckbox(
              value: _terms,
              onChanged: (v) => setState(() => _terms = v),
              label: 'I agree to all the Terms and Privacy policy',
              labelColor: AppColors.primary,
              labelSpan: TextSpan(
                text: 'I agree to all the ',
                children: [
                  InlineLink(
                    text: 'Terms',
                    style: linkStyle,
                    onTap: _openTerms,
                  ),
                  const TextSpan(text: ' and '),
                  InlineLink(
                    text: 'Privacy policy',
                    style: linkStyle,
                    onTap: _openPrivacy,
                  ),
                ],
              ),
              errorText: _errors['terms_and_conditions'],
            ),
            LabeledCheckbox(
              value: _age,
              onChanged: (v) => setState(() => _age = v),
              label:
                  'I understand this platform is for experienced professionals',
              labelColor: AppColors.primary,
              errorText: _errors['age_verification'],
            ),
            LabeledCheckbox(
              value: _searchAuthorization,
              onChanged: (v) => setState(() => _searchAuthorization = v),
              label: 'Allow employers to find my profile in search',
              labelColor: AppColors.primary,
            ),
            const SizedBox(height: AppSpacing.md),
            SocialSignInRow(
              onProvider: _handleSocial,
              dividerLabel: 'or sign up with',
            ),
          ],
        ),
      ),
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AccentButton(
            label: 'Continue to About you',
            onPressed: _submit,
            isLoading: busy,
            height: _kButtonHeight,
          ),
          AuthFooterLink(
            prompt: 'Already have an account?',
            action: 'Sign in',
            actionColor: AppColors.action,
            onPressed: () => Navigator.pushNamedAndRemoveUntil(
              context,
              AppRoutes.login,
              (_) => false,
            ),
          ),
        ],
      ),
    );
  }
}
