import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../public/app_icons.dart';
import '../../stylesheet/app_colors.dart';
import '../../stylesheet/app_radius.dart';
import '../../stylesheet/app_spacing.dart';
import '../../stylesheet/app_text.dart';
import '../../store/common/role_store.dart';
import '../employer/employer_routes.dart';
import 'app_routes.dart';
import 'role_routes.dart';

const double _kCodeSize = 99;
const double _kButtonHeight = 52;

/// Fallback for unknown routes (the App-NotFound board).
class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  void _goHome(BuildContext context) => Navigator.pushNamedAndRemoveUntil(
    context,
    homeRouteFor(context.read<RoleStore>().role),
    (_) => false,
  );

  void _contactSupport(BuildContext context) => Navigator.pushNamed(
    context,
    context.read<RoleStore>().isEmployer ? EmployerRoutes.help : AppRoutes.help,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.maybePop(context),
          icon: const Icon(AppIcons.back),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl + AppSpacing.xxs * 2,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ExcludeSemantics(
                        child: Text(
                          '404',
                          style: AppText.hero.copyWith(
                            fontSize: _kCodeSize,
                            height: 1,
                            letterSpacing: -6,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Semantics(
                        header: true,
                        child: const Text(
                          'Page not found',
                          textAlign: TextAlign.center,
                          style: AppText.titleLarge,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'The link may be broken or the page may have moved.',
                        textAlign: TextAlign.center,
                        style: AppText.bodyLarge.copyWith(
                          fontWeight: FontWeight.w400,
                          color: AppColors.subtle,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter,
                0,
                AppSpacing.gutter,
                AppSpacing.xl,
              ),
              child: Column(
                children: [
                  FilledButton(
                    onPressed: () => _goHome(context),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(_kButtonHeight),
                      backgroundColor: AppColors.action,
                      shape: RoundedRectangleBorder(
                        borderRadius: AppRadius.buttonRadius,
                      ),
                    ),
                    child: Text(
                      'Go to home',
                      style: AppText.button.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  OutlinedButton(
                    onPressed: () => _contactSupport(context),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(_kButtonHeight),
                      foregroundColor: AppColors.ink,
                      side: const BorderSide(
                        color: AppColors.borderStrong,
                        width: 1.5,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: AppRadius.buttonRadius,
                      ),
                    ),
                    child: Text(
                      'Contact support',
                      style: AppText.button.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
