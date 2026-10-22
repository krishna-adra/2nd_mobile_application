import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../components/auth/auth_footer_link.dart';
import '../../components/auth/email_sent_badge.dart';
import '../../components/common/buttons/accent_button.dart';
import '../../components/common/layout/auth_scaffold.dart';
import '../../public/app_icons.dart';
import '../../store/common/session_store.dart';
import '../../stylesheet/app_colors.dart';
import '../../stylesheet/app_spacing.dart';
import '../../stylesheet/app_text.dart';
import '../../utils/external_link.dart';
import '../../utils/toast.dart';
import '../common/app_routes.dart';

/// Seconds before the reset link can be requested again (web: 90s resend timer).
const int _kResendSeconds = 90;

/// Confirms the reset mail was sent and offers a timed resend.
class CheckEmailScreen extends StatefulWidget {
  const CheckEmailScreen({super.key, required this.email});

  final String email;

  @override
  State<CheckEmailScreen> createState() => _CheckEmailScreenState();
}

class _CheckEmailScreenState extends State<CheckEmailScreen> {
  int _remaining = _kResendSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _remaining = _kResendSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_remaining <= 1) t.cancel();
      setState(() => _remaining--);
    });
  }

  Future<void> _resend() async {
    final store = context.read<SessionStore>();
    final message = await store.forgotPassword(widget.email);
    if (!mounted) return;
    showToast(context, message ?? store.error ?? 'Could not resend the email');
    if (message != null) _startTimer();
  }

  void _openEmailApp() => openInboxApp(context);

  String get _countdown =>
      '${_remaining ~/ 60}:${(_remaining % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final canResend = _remaining <= 0;
    return AuthScaffold(
      isBodyCentered: true,
      bodyGutter: AppSpacing.section,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const EmailSentBadge(),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Check your email',
            textAlign: TextAlign.center,
            style: AppText.hero.copyWith(fontSize: 26),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text.rich(
            TextSpan(
              text: 'We sent a reset link to\n',
              children: [
                TextSpan(
                  text: widget.email,
                  style: AppText.bodyLarge.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.heading,
                  ),
                ),
              ],
            ),
            textAlign: TextAlign.center,
            style: AppText.bodyMedium.copyWith(
              fontSize: 14,
              height: 1.55,
              color: AppColors.muted,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextButton.icon(
            onPressed: _openEmailApp,
            icon: const Icon(AppIcons.mailOutline, size: 20),
            label: Text(
              'Open email app',
              style: AppText.labelLarge.copyWith(color: AppColors.primaryDark),
            ),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primaryDark,
              minimumSize: const Size(0, 44),
            ),
          ),
        ],
      ),
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AccentButton(
            label: 'Back to sign in',
            onPressed: () => Navigator.pushNamedAndRemoveUntil(
              context,
              AppRoutes.login,
              (_) => false,
            ),
          ),
          AuthFooterLink(
            prompt: 'Didn’t get it?',
            action: canResend ? 'Resend' : 'Resend in $_countdown',
            onPressed: canResend ? _resend : null,
          ),
        ],
      ),
    );
  }
}
