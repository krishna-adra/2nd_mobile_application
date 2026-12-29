import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../store/professional/profile_resume_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';
import 'navi_resume_tab.dart';
import 'tailored_resumes_tab.dart';

/// The resume card of the profile with its three tabs: the user's own file
/// ([original]), the resume Navi generated and the customised resumes (web
/// `ResumeTabs`). "Your Resume" is the default tab.
class ResumeTabs extends StatelessWidget {
  const ResumeTabs({super.key, required this.original});

  /// Body of the "Your Resume" tab.
  final Widget original;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<ProfileResumeStore>();
    final tab = store.tab;
    return SurfaceCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm + 2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (final t in ResumeTab.values)
                Expanded(
                  child: _TabButton(
                    tab: t,
                    selected: t == tab,
                    onTap: () => store.selectTab(t),
                  ),
                ),
            ],
          ),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: AppSpacing.sm),
          switch (tab) {
            ResumeTab.original => original,
            ResumeTab.generated => const NaviResumeTab(),
            ResumeTab.tailored => const TailoredResumesTab(),
          },
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.tab,
    required this.selected,
    required this.onTap,
  });

  final ResumeTab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: tab.label,
    excludeSemantics: true,
    onTap: onTap,
    child: InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? AppColors.primary : Colors.transparent,
              width: 2.5,
            ),
          ),
        ),
        child: Text(
          tab.label,
          textAlign: TextAlign.center,
          style: AppText.labelLarge.copyWith(
            color: selected ? AppColors.primary : AppColors.subtle,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ),
    ),
  );
}
