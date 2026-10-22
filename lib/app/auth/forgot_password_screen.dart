import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../components/auth/auth_footer_link.dart';
import '../../components/common/buttons/accent_button.dart';
import '../../components/common/fields/app_text_field.dart';
import '../../components/common/layout/auth_scaffold.dart';
import '../../public/app_icons.dart';
import '../../store/common/session_store.dart';
import '../../stylesheet/app_colors.dart';
import '../../stylesheet/app_spacing.dart';
import '../../stylesheet/app_text.dart';
import '../../utils/toast.dart';
import '../../validate/common/validators.dart';
import '../common/app_routes.dart';
import '../../components/common/fields/field_requirement.dart';

const double _kBadgeRadius = 26;

/// Asks for the account email and requests a reset link.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _email = TextEditingController();
  FormErrors _errors = const {};

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final errors = validateForgotPassword(email: _email.text);
    setState(() => _errors = errors);
    if (errors.isNotEmpty) return;

    final store = context.read<SessionStore>();
    final message = await store.forgotPassword(_email.text.trim());
    if (!mounted) return;
    if (message == null) {
      showToast(context, store.error ?? 'Could not send the reset link');
      return;
    }
    await Navigator.pushReplacementNamed(
      context,
      AppRoutes.checkEmail,
      arguments: _email.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.select<SessionStore, bool>((s) => s.isBusy);
    return AuthScaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: AppColors.action,
              borderRadius: BorderRadius.circular(_kBadgeRadius),
            ),
            child: const Icon(
              AppIcons.lockReset,
              size: 36,
              color: AppColors.white,
            ),
          ),
          const SizedBox(height: AppSpacing.section),
          const Text('Forgot your\npassword?', style: AppText.hero),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Enter the email you signed up with. We’ll send a secure link to reset it.',
            style: AppText.bodyMedium.copyWith(fontSize: 14, height: 1.5),
          ),
          const SizedBox(height: AppSpacing.section),
          AppTextField(
            controller: _email,
            label: 'Email',
            requirement: FieldRequirement.required,
            hint: 'name@example.com',
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.email],
            onSubmitted: (_) => _submit(),
            errorText: _errors['email_id'],
          ),
        ],
      ),
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AccentButton(
            label: 'Send reset link',
            onPressed: _submit,
            isLoading: busy,
          ),
          AuthFooterLink(
            prompt: 'Remembered it?',
            action: 'Sign in',
            onPressed: () => Navigator.maybePop(context),
          ),
        ],
      ),
    );
  }
}
