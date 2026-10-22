import 'package:flutter/material.dart';

import '../../components/auth/onboarding_page.dart';
import '../../components/common/buttons/accent_button.dart';
import '../../stylesheet/app_colors.dart';
import '../../stylesheet/app_spacing.dart';
import '../common/app_routes.dart';
import 'onboarding_slides.dart';

const Duration _kPageDuration = Duration(milliseconds: 280);

/// First-run welcome: swipe through the pages, "Next" advances, the last page
/// offers "Get started". "Skip" jumps to sign in.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _page = 0;

  bool get _isLast => _page == kOnboardingSlides.length - 1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    for (final slide in kOnboardingSlides) {
      precacheImage(AssetImage(slide.image), context);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _skip() => Navigator.pushReplacementNamed(context, AppRoutes.login);

  void _next() {
    if (_isLast) {
      Navigator.pushNamed(context, AppRoutes.pathway);
    } else {
      _controller.nextPage(duration: _kPageDuration, curve: Curves.easeOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: kOnboardingSlides.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (_, i) => OnboardingPage(
                slide: kOnboardingSlides[i],
                index: i,
                total: kOnboardingSlides.length,
                onSkip: _skip,
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                24,
                AppSpacing.xs,
                24,
                AppSpacing.lg,
              ),
              child: AccentButton(
                label: _isLast ? 'Get started' : 'Next',
                onPressed: _next,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
