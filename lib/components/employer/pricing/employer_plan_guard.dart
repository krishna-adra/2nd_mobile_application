import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/employer/employer_routes.dart';
import '../../../store/common/user_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../utils/toast.dart';

const String _kRecruiterMessage =
    'As a recruiter, you don’t have access to the pricing plan page.';

/// Keeps recruiters out of the pricing and checkout pages (web: security
/// hardening redirect): they are sent home with a short notice.
class EmployerPlanGuard extends StatefulWidget {
  const EmployerPlanGuard({super.key, required this.child});

  final Widget child;

  @override
  State<EmployerPlanGuard> createState() => _EmployerPlanGuardState();
}

class _EmployerPlanGuardState extends State<EmployerPlanGuard> {
  bool _redirected = false;

  void _sendHome() {
    _redirected = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(
        Navigator.pushNamedAndRemoveUntil(
          context,
          EmployerRoutes.home,
          (_) => false,
        ),
      );
      showToast(context, _kRecruiterMessage);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isRecruiter = context.select<UserStore, bool>(
      (user) => user.summary?.isRecruiter ?? false,
    );
    if (isRecruiter && !_redirected) _sendHome();
    return isRecruiter
        ? const Scaffold(backgroundColor: AppColors.bg)
        : widget.child;
  }
}
