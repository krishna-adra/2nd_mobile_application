import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../components/auth/splash_loading_bar.dart';
import '../../public/app_images.dart';
import '../../store/common/role_store.dart';
import '../../store/common/session_store.dart';
import '../../stylesheet/app_colors.dart';
import '../../stylesheet/app_text.dart';
import '../common/app_routes.dart';
import '../common/role_routes.dart';

const Duration _kSplashDuration = Duration(milliseconds: 1800);
const double _kLogoCard = 108;
const double _kLogoWidth = 76;
const double _kLogoRadius = 32;
const double _kTitleGap = 30;
const double _kWashAlpha = 0.78;

/// Brand splash: the team photo under a brand-blue wash, the logo card, the name
/// and the loading bar, all drawn from the first frame (the native launch screen
/// is only a flat brand-blue colour, with no logo). After a short pause it routes like the web `ProfAuth`: a
/// token goes to the home of the signed-in role (professional or employer),
/// otherwise to onboarding.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    final signedIn = context.read<SessionStore>().isSignedIn;
    final home = homeRouteFor(context.read<RoleStore>().role);
    _timer = Timer(_kSplashDuration, () {
      if (mounted) {
        Navigator.pushReplacementNamed(
          context,
          signedIn ? home : AppRoutes.onboarding,
        );
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(const AssetImage(AppImages.onboardingMeeting), context);
    precacheImage(const AssetImage(AppImages.brandMark), context);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            AppImages.onboardingMeeting,
            fit: BoxFit.cover,
            excludeFromSemantics: true,
          ),
          ColoredBox(color: AppColors.primary.withValues(alpha: _kWashAlpha)),
          const Column(
            children: [
              Spacer(),
              _LogoCard(),
              Expanded(child: _Title()),
            ],
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SplashLoadingBar(),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 56),
                    child: Text(
                      'INFINITE POSSIBILITIES',
                      style: AppText.eyebrow.copyWith(
                        letterSpacing: 3,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Logo card above the title.
class _LogoCard extends StatelessWidget {
  const _LogoCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _kLogoCard,
      height: _kLogoCard,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(_kLogoRadius),
      ),
      child: Image.asset(
        AppImages.brandMark,
        width: _kLogoWidth,
        semanticLabel: '2nd Careers',
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, _kTitleGap, 32, 0),
      child: Align(
        alignment: Alignment.topCenter,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '2nd Careers',
              style: AppText.hero.copyWith(
                fontSize: 26,
                letterSpacing: -1,
                color: AppColors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Extend, pivot and restart your career',
              textAlign: TextAlign.center,
              style: AppText.bodyLarge.copyWith(color: AppColors.white),
            ),
          ],
        ),
      ),
    );
  }
}
