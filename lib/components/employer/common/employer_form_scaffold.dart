import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../professional/profile/page_header.dart';

/// A full employer form page: the white back-arrow header, the scrolling
/// [body] and a pinned [footer] on a white bar (Cancel and Save buttons).
class EmployerFormScaffold extends StatelessWidget {
  const EmployerFormScaffold({
    super.key,
    required this.title,
    required this.body,
    required this.footer,
  });

  final String title;
  final Widget body;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          PageHeader(title: title),
          Expanded(child: body),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.white,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              14,
              AppSpacing.gutter,
              AppSpacing.sm,
            ),
            child: footer,
          ),
        ),
      ),
    );
  }
}
