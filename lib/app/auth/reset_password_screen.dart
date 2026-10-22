import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../components/common/buttons/accent_button.dart';
import '../../components/common/fields/app_text_field.dart';
import '../../components/common/layout/auth_scaffold.dart';
import '../../components/common/layout/screen_heading.dart';
import '../../components/auth/password_strength_card.dart';
import '../../store/common/session_store.dart';
import '../../stylesheet/app_spacing.dart';
import '../../utils/toast.dart';
import '../../validate/common/validators.dart';
import '../common/app_routes.dart';
import '../../components/common/fields/field_requirement.dart';

/// Sets a new password for the account that opened the reset link.
class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key, required this.email, this.token});

  final String email;
  final String? token;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  FormErrors _errors = const {};

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final errors = validateResetPassword(
      email: widget.email,
      password: _password.text,
      confirm: _confirm.text,
    );
    setState(() => _errors = errors);
    if (errors.isNotEmpty) return;

    final store = context.read<SessionStore>();
    final message = await store.resetPassword(
      widget.email,
      _password.text,
      token: widget.token,
    );
    if (!mounted) return;
    if (message == null) {
      showToast(
        context,
        store.error ?? 'Reset password failed. Please try again.',
      );
      return;
    }
    showToast(context, message);
    await Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.login,
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.select<SessionStore, bool>((s) => s.isBusy);
    return AuthScaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ScreenHeading(
            title: 'Set a new\npassword',
            subtitle: 'Choose something you haven’t used before.',
          ),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            controller: _password,
            label: 'New password',
            requirement: FieldRequirement.required,
            hint: 'New password',
            isPassword: true,
            autofillHints: const [AutofillHints.newPassword],
            onChanged: (_) => setState(() {}),
            errorText: _errors['password'],
          ),
          const SizedBox(height: 10),
          AppTextField(
            controller: _confirm,
            label: 'Confirm password',
            requirement: FieldRequirement.required,
            hint: 'Type it again',
            isPassword: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            errorText: _errors['confirm_password'],
          ),
          const SizedBox(height: AppSpacing.lg),
          PasswordStrengthCard(password: _password.text),
        ],
      ),
      bottom: AccentButton(
        label: 'Update password',
        onPressed: _submit,
        isLoading: busy,
      ),
    );
  }
}
