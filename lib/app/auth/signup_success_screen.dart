import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../components/auth/success_header.dart';
import '../../components/auth/success_tips_card.dart';
import '../../components/common/buttons/accent_button.dart';
import '../../public/app_icons.dart';
import '../../store/common/signup_store.dart';
import '../../stylesheet/app_colors.dart';
import '../../stylesheet/app_radius.dart';
import '../../stylesheet/app_shadows.dart';
import '../../stylesheet/app_spacing.dart';
import '../../stylesheet/app_text.dart';
import '../common/app_routes.dart';

const double _kCardOverlap = 40;
const double _kButtonHeight = 56;
const double _kIconTile = 44;
const double _kIconTileRadius = 14;

/// Signup finished: celebration header, verify-email card and the tips list
/// from the web success page.
class SignupSuccessScreen extends StatelessWidget {
  const SignupSuccessScreen({super.key, required this.tips});

  final List<({String title, String content})> tips;

  void _goToSignIn(BuildContext context) =>
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);

  @override
  Widget build(BuildContext context) {
    final email = context.read<SignupStore>().email;
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SuccessHeader(
                    title: 'Welcome aboard!',
                    subtitle: 'Your 2nd Careers account is ready.',
                  ),
                  Transform.translate(
                    offset: const Offset(0, -_kCardOverlap),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.gutter,
                      ),
                      child: Column(
                        children: [
                          _VerifyCard(email: email),
                          const SizedBox(height: AppSpacing.lg),
                          SuccessTipsCard(tips: tips),
                        ],
                      ),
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
                AppSpacing.md,
                AppSpacing.gutter,
                AppSpacing.lg,
              ),
              child: AccentButton(
                label: 'Go to sign in',
                height: _kButtonHeight,
                onPressed: () => _goToSignIn(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VerifyCard extends StatelessWidget {
  const _VerifyCard({required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadius.cardRadius,
        boxShadow: AppShadows.card,
      ),
      child: Row(
        children: [
          Container(
            width: _kIconTile,
            height: _kIconTile,
            decoration: BoxDecoration(
              color: AppColors.errorTint,
              borderRadius: BorderRadius.circular(_kIconTileRadius),
            ),
            child: const Icon(AppIcons.mail, size: 24, color: AppColors.error),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Verify your email',
                  style: AppText.bodyLarge.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.heading,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'We sent a link to $email',
                  style: AppText.bodyMedium.copyWith(
                    fontSize: 12,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
