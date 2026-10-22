import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../components/auth/auth_footer_link.dart';
import '../../../components/auth/labeled_checkbox.dart';
import '../../../components/common/buttons/accent_button.dart';
import '../../../components/common/inline_link.dart';
import '../../../components/common/fields/app_text_field.dart';
import '../../../components/employer/auth/employer_signup_header.dart';
import '../../../config/app_config.dart';
import '../../../store/employer/employer_signup_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../utils/external_link.dart';
import '../../../utils/toast.dart';
import '../../../validate/common/validators.dart';
import '../../../validate/employer/employer_signup_validator.dart';
import '../../common/app_routes.dart';
import '../employer_routes.dart';
import '../../../components/common/fields/field_requirement.dart';

const double _kFieldGap = 14;
const String _kPasswordHint =
    '8-20 characters with an uppercase letter, a lowercase letter, a number and a special character.';

/// Employer signup step 1: email, organisation name, password and consent
/// (web: new_user_signup). A user who already finished this step goes on to
/// the details.
class EmployerSignupAccountScreen extends StatefulWidget {
  const EmployerSignupAccountScreen({super.key});

  @override
  State<EmployerSignupAccountScreen> createState() =>
      _EmployerSignupAccountScreenState();
}

class _EmployerSignupAccountScreenState
    extends State<EmployerSignupAccountScreen> {
  final _email = TextEditingController();
  final _organization = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _terms = false;
  FormErrors _errors = const {};
  int _formEpoch = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _skipIfDone());
  }

  @override
  void dispose() {
    _email.dispose();
    _organization.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _skipIfDone() {
    if (!mounted) return;
    final store = context.read<EmployerSignupStore>();
    if (store.hasAccountStep) {
      unawaited(
        Navigator.pushReplacementNamed(context, EmployerRoutes.signupDetails),
      );
    }
  }

  /// Back from the next step: the form starts empty, like a fresh page.
  void _resetForm() {
    for (final c in [_email, _organization, _password, _confirm]) {
      c.clear();
    }
    TextInput.finishAutofillContext(shouldSave: false);
    setState(() {
      _terms = false;
      _errors = const {};
      _formEpoch++;
    });
  }

  Future<void> _submit() async {
    final errors = validateEmployerAccount(
      email: _email.text,
      organizationName: _organization.text,
      password: _password.text,
      confirm: _confirm.text,
      acceptedTerms: _terms,
    );
    setState(() => _errors = errors);
    if (errors.isNotEmpty) return;

    final store = context.read<EmployerSignupStore>();
    final ok = await store.submitAccount(
      email: _email.text.trim(),
      organizationName: _organization.text.trim(),
      password: _password.text,
    );
    if (!mounted) return;
    if (ok) {
      await Navigator.pushNamed(context, EmployerRoutes.signupDetails);
      if (mounted) _resetForm();
    } else {
      showToast(context, store.error ?? 'Signup failed. Please try again.');
    }
  }

  void _handleTermsChanged(bool value) => setState(() => _terms = value);

  void _openTerms() => openUrl(context, AppConfig.termsUrl);

  void _openPrivacy() => openUrl(context, AppConfig.privacyUrl);

  void _goToSignIn() =>
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);

  @override
  Widget build(BuildContext context) {
    final busy = context.select<EmployerSignupStore, bool>((s) => s.isBusy);
    final linkStyle = AppText.bodyMedium.copyWith(
      fontSize: 13,
      fontWeight: FontWeight.w800,
      color: AppColors.primaryDark,
    );
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            AppSpacing.lg,
            AppSpacing.gutter,
            AppSpacing.md,
          ),
          child: AutofillGroup(
            key: ValueKey(_formEpoch),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const EmployerSignupHeader(
                  step: 1,
                  title: 'Create your employer account.',
                  subtitle: 'Find experienced talent for your organisation.',
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  controller: _email,
                  label: 'Email address',
                  requirement: FieldRequirement.required,
                  hint: 'name@company.com',
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  errorText: _errors['email_id'],
                ),
                const SizedBox(height: _kFieldGap),
                AppTextField(
                  controller: _organization,
                  label: 'Organisation name',
                  requirement: FieldRequirement.required,
                  hint: 'Enter your organisation name here!',
                  autofillHints: const [AutofillHints.organizationName],
                  errorText: _errors['organization_name'],
                ),
                const SizedBox(height: _kFieldGap),
                AppTextField(
                  controller: _password,
                  label: 'Set password',
                  requirement: FieldRequirement.required,
                  hint: 'Enter your password here',
                  isPassword: true,
                  autofillHints: const [AutofillHints.newPassword],
                  helperText: _kPasswordHint,
                  errorText: _errors['password'],
                ),
                const SizedBox(height: _kFieldGap),
                AppTextField(
                  controller: _confirm,
                  label: 'Confirm password',
                  requirement: FieldRequirement.required,
                  hint: 'Enter your password here',
                  isPassword: true,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.newPassword],
                  errorText: _errors['confirm_password'],
                ),
                const SizedBox(height: AppSpacing.xxs),
                LabeledCheckbox(
                  value: _terms,
                  onChanged: _handleTermsChanged,
                  label: 'I agree to the Terms and Privacy Policy.',
                  labelColor: AppColors.subtle,
                  labelSpan: TextSpan(
                    text: 'I agree to the ',
                    children: [
                      InlineLink(
                        text: 'Terms',
                        style: linkStyle,
                        onTap: _openTerms,
                      ),
                      const TextSpan(text: ' and '),
                      InlineLink(
                        text: 'Privacy Policy',
                        style: linkStyle,
                        onTap: _openPrivacy,
                      ),
                      const TextSpan(text: '.'),
                    ],
                  ),
                  errorText: _errors['terms_and_conditions'],
                ),
                const SizedBox(height: AppSpacing.xxs),
                AccentButton(
                  label: 'Create account',
                  loadingLabel: 'Creating account…',
                  onPressed: _submit,
                  isLoading: busy,
                ),
                AuthFooterLink(
                  prompt: 'Already have an account?',
                  action: 'Sign in',
                  actionColor: AppColors.primaryDark,
                  onPressed: _goToSignIn,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
