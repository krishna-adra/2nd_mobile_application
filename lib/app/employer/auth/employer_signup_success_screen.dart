import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/common/buttons/accent_button.dart';
import '../../../components/employer/auth/employer_success_header.dart';
import '../../../components/employer/auth/employer_tip_card.dart';
import '../../../json/employer/employer_auth_json.dart';
import '../../../public/app_icons.dart';
import '../../../store/employer/employer_signup_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../employer_routes.dart';

const List<IconData> _tipIcons = [
  AppIcons.company,
  AppIcons.groups,
  AppIcons.autoAwesome,
];
const List<Color> _tipTints = [
  AppColors.primaryTint,
  AppColors.errorTint,
  AppColors.primaryTint,
];

/// Employer signup finished (web: signup_success): a welcome, the verify-email
/// notice and three pro tips. The dashboard button goes through the sign-in
/// page until the email is verified.
class EmployerSignupSuccessScreen extends StatefulWidget {
  const EmployerSignupSuccessScreen({super.key});

  @override
  State<EmployerSignupSuccessScreen> createState() =>
      _EmployerSignupSuccessScreenState();
}

class _EmployerSignupSuccessScreenState
    extends State<EmployerSignupSuccessScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _redirectIfIncomplete(),
    );
  }

  void _redirectIfIncomplete() {
    if (!mounted) return;
    if (!context.read<EmployerSignupStore>().hasDetailsStep) {
      unawaited(
        Navigator.pushReplacementNamed(context, EmployerRoutes.signupAccount),
      );
    }
  }

  void _goToDashboard() => Navigator.pushNamedAndRemoveUntil(
    context,
    EmployerRoutes.home,
    (_) => false,
  );

  @override
  Widget build(BuildContext context) {
    final store = context.read<EmployerSignupStore>();
    final tips =
        context.watch<EmployerAuthJson?>()?.tips ??
        const <({String title, String content})>[];
    final name = store.firstName.isEmpty ? '' : ', ${store.firstName}';
    final organisation = store.organizationName.isEmpty
        ? 'Your organisation'
        : store.organizationName;
    final mailNote = store.email.isEmpty
        ? 'We sent you a verification email.'
        : 'We sent a verification email to ${store.email}.';
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  EmployerSuccessHeader(
                    title: 'You’re in$name!',
                    message: '$organisation is set up. $mailNote',
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.gutter,
                      28,
                      AppSpacing.gutter,
                      AppSpacing.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            'Pro tips',
                            style: AppText.labelLarge.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppColors.heading,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        for (final (i, tip) in tips.indexed) ...[
                          if (i > 0) const SizedBox(height: 10),
                          EmployerTipCard(
                            icon: _tipIcons[i % _tipIcons.length],
                            tint: _tipTints[i % _tipTints.length],
                            title: tip.title,
                            content: tip.content,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter,
                0,
                AppSpacing.gutter,
                AppSpacing.lg,
              ),
              child: AccentButton(
                label: 'Go to my dashboard',
                onPressed: _goToDashboard,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
