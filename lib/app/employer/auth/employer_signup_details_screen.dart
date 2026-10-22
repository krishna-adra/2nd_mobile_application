import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/auth/auth_footer_link.dart';
import '../../../components/common/skeleton/form_skeleton.dart';
import '../../../components/employer/auth/employer_details_form.dart';
import '../../../components/employer/auth/employer_signup_header.dart';
import '../../../config/app_config.dart';
import '../../../json/employer/employer_auth_json.dart';
import '../../../store/employer/employer_signup_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../utils/external_link.dart';
import '../../../utils/toast.dart';
import '../employer_routes.dart';

const double _kSkeletonHeight = 520;

/// Employer signup step 2: contact person and organisation details (web:
/// employer_account_details). Needs step 1 done and skips ahead when this
/// step is already complete.
class EmployerSignupDetailsScreen extends StatefulWidget {
  const EmployerSignupDetailsScreen({super.key});

  @override
  State<EmployerSignupDetailsScreen> createState() =>
      _EmployerSignupDetailsScreenState();
}

class _EmployerSignupDetailsScreenState
    extends State<EmployerSignupDetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _redirectIfOutOfOrder(),
    );
  }

  void _redirectIfOutOfOrder() {
    if (!mounted) return;
    final store = context.read<EmployerSignupStore>();
    if (store.hasDetailsStep) {
      unawaited(
        Navigator.pushReplacementNamed(context, EmployerRoutes.signupSuccess),
      );
    } else if (!store.hasAccountStep) {
      unawaited(
        Navigator.pushReplacementNamed(context, EmployerRoutes.signupAccount),
      );
    }
  }

  Future<void> _submit(EmployerDetailsInput input) async {
    final store = context.read<EmployerSignupStore>();
    final ok = await store.submitDetails(
      firstName: input.firstName,
      lastName: input.lastName,
      designation: input.designation,
      industry: input.industry,
      organizationType: input.organizationType,
      website: input.website,
      city: input.city,
      country: input.country,
      dialCode: input.dialCode,
      countryIso: input.countryIso,
      phone: input.phone,
    );
    if (!mounted) return;
    if (ok) {
      await Navigator.pushNamedAndRemoveUntil(
        context,
        EmployerRoutes.signupSuccess,
        (_) => false,
      );
    } else {
      showToast(
        context,
        store.error ?? 'Saving your details failed. Please try again.',
      );
    }
  }

  void _handleSupport() => openEmailApp(context, to: AppConfig.supportEmail);

  @override
  Widget build(BuildContext context) {
    final data = context.watch<EmployerAuthJson?>();
    final busy = context.select<EmployerSignupStore, bool>((s) => s.isBusy);
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            AppSpacing.lg,
            AppSpacing.gutter,
            AppSpacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const EmployerSignupHeader(
                step: 2,
                title: 'Tell us about you.',
                subtitle: 'This helps professionals trust your job posts.',
              ),
              const SizedBox(height: AppSpacing.lg),
              if (data == null)
                const SizedBox(height: _kSkeletonHeight, child: FormSkeleton())
              else
                EmployerDetailsForm(
                  data: data,
                  isBusy: busy,
                  onSubmit: _submit,
                ),
              AuthFooterLink(
                prompt: 'Need a hand?',
                action: 'Contact support',
                actionColor: AppColors.primaryDark,
                onPressed: _handleSupport,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
