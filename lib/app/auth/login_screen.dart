import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../components/common/buttons/accent_button.dart';
import '../../components/common/buttons/social_sign_in_row.dart';
import '../../components/common/fields/app_text_field.dart';
import '../../components/common/inline_link.dart';
import '../../components/common/layout/screen_heading.dart';
import '../../config/app_config.dart';
import '../../models/common/session.dart';
import '../../public/app_images.dart';
import '../../store/common/session_store.dart';
import '../../store/common/signup_store.dart';
import '../../store/employer/employer_signup_store.dart';
import '../../stylesheet/app_colors.dart';
import '../../stylesheet/app_spacing.dart';
import '../../stylesheet/app_text.dart';
import '../../utils/external_link.dart';
import '../../utils/toast.dart';
import '../../validate/common/validators.dart';
import '../common/app_routes.dart';
import '../common/role_routes.dart';
import '../employer/employer_routes.dart';
import '../../components/common/fields/field_requirement.dart';

const double _kHeroSize = 32;
const double _kPillHeight = 40;

/// Email + password sign in. After login it follows the web rules: resume an
/// unfinished signup, else go to the page the user originally wanted, else the
/// home of the role the backend reports (professional or employer; the web has
/// one login for both).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  FormErrors _errors = const {};
  int _formEpoch = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _clearStores());
  }

  /// A signup or message left over from an earlier visit must not show.
  void _clearStores() {
    if (!mounted) return;
    context.read<SessionStore>().clearLoginState();
    context.read<SignupStore>().reset();
    context.read<EmployerSignupStore>().reset();
  }

  /// Like the web re-mounting the page: empty fields, no errors, password
  /// hidden again and no autofill leftovers.
  void _resetForm() {
    _email.clear();
    _password.clear();
    TextInput.finishAutofillContext(shouldSave: false);
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _errors = const {};
      _formEpoch++;
    });
    _clearStores();
  }

  /// Opens another screen; coming back finds the form empty.
  Future<void> _open(String route) async {
    await Navigator.pushNamed(context, route);
    if (mounted) _resetForm();
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final errors = validateLogin(email: _email.text, password: _password.text);
    setState(() => _errors = errors);
    if (errors.isNotEmpty) return;

    final session = context.read<SessionStore>();
    final signup = context.read<SignupStore>();
    final result = await session.login(_email.text, _password.text);
    if (!mounted) return;

    if (result == null) {
      final message = session.error;
      if (message != null) showToast(context, message);
      return;
    }
    _routeAfterLogin(result, session, signup);
  }

  void _routeAfterLogin(
    Session result,
    SessionStore session,
    SignupStore signup,
  ) {
    if (result.registrationStatus.isNotEmpty) {
      final String? route;
      if (result.isEmployer) {
        context.read<EmployerSignupStore>().resumeFrom(
          result.email,
          result.registrationStatus,
        );
        route = EmployerRoutes.signupRouteAfter(result.registrationStatus);
      } else {
        signup.resumeFrom(result.email, result.registrationStatus);
        route = AppRoutes.signupRouteAfter(result.registrationStatus);
      }
      if (route != null) {
        Navigator.pushReplacementNamed(context, route);
        return;
      }
    }
    final target = landingRoute(result, wanted: session.redirectTo);
    session.redirectTo = null;
    Navigator.pushNamedAndRemoveUntil(context, target, (_) => false);
  }

  Future<void> _resend() async {
    final sent = await context.read<SessionStore>().resendVerification(
      _email.text.trim(),
    );
    if (mounted) {
      showToast(
        context,
        sent ? 'Verification email sent' : 'Could not resend the email',
      );
    }
  }

  void _social(String provider) =>
      showToast(context, '$provider sign in is not available in the app yet');

  void _contactSupport() => openEmailApp(context, to: AppConfig.supportEmail);

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionStore>();
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.gutter,
                  AppSpacing.lg,
                  AppSpacing.gutter,
                  0,
                ),
                child: AutofillGroup(
                  key: ValueKey(_formEpoch),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Image.asset(
                            AppImages.brandWordmark,
                            height: 30,
                            semanticLabel: '2nd Careers',
                          ),
                          _SignUpPill(
                            onPressed: () => _open(AppRoutes.pathway),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      const ScreenHeading(
                        title: 'Welcome\nback.',
                        subtitle: 'Sign in to keep building your next chapter.',
                        titleSize: _kHeroSize,
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      AppTextField(
                        controller: _email,
                        label: 'Email',
                        requirement: FieldRequirement.required,
                        hint: 'name@example.com',
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        errorText: _errors['email_id'],
                      ),
                      const SizedBox(height: 10),
                      AppTextField(
                        controller: _password,
                        label: 'Password',
                        requirement: FieldRequirement.required,
                        hint: 'Enter your password',
                        isPassword: true,
                        autofillHints: const [AutofillHints.password],
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _submit(),
                        errorText: _errors['password'],
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => _open(AppRoutes.forgotPassword),
                          child: Text(
                            'Forgot password?',
                            style: AppText.labelLarge.copyWith(
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ),
                      ),
                      if (session.canResendVerification)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton(
                            onPressed: _resend,
                            child: Text(
                              'Resend verification email',
                              style: AppText.labelLarge.copyWith(
                                color: AppColors.primaryDark,
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: AppSpacing.xxs),
                      AccentButton(
                        label: 'Sign in securely',
                        loadingLabel: 'Signing in…',
                        onPressed: _submit,
                        isLoading: session.isBusy,
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      SocialSignInRow(onProvider: _social),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter,
                AppSpacing.md,
                AppSpacing.gutter,
                AppSpacing.lg,
              ),
              child: Text.rich(
                TextSpan(
                  text: 'Trouble signing in? ',
                  children: [
                    InlineLink(
                      text: 'Contact support',
                      style: AppText.bodyMedium.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppColors.heading,
                      ),
                      onTap: _contactSupport,
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
                style: AppText.bodyMedium.copyWith(
                  fontSize: 12,
                  color: AppColors.muted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SignUpPill extends StatelessWidget {
  const _SignUpPill({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onPressed,
        child: Container(
          height: _kPillHeight,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          alignment: Alignment.center,
          child: Text(
            'Sign up',
            style: AppText.labelLarge.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.heading,
            ),
          ),
        ),
      ),
    );
  }
}
