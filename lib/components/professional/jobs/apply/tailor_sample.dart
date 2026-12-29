import 'package:flutter/material.dart';

import '../../../../models/professional/apply_check.dart';
import '../../../../stylesheet/app_colors.dart';
import '../../../../stylesheet/app_spacing.dart';
import '../../../../stylesheet/app_text.dart';

const String kSampleLink =
    'Click here to view a sample of how Navi can help customise your resume for this job';
const String kSampleIntro =
    'Here is a sample of how Navi can help customise your resume for this job:';
const String kSampleLoading =
    'Preparing a sample of how Navi can customise your resume for this job...';
const String kSampleFallback =
    'Navi can pick the parts of your experience that matter most for this job and write them up for you.';

/// The "sample of how Navi can customise your resume" area of the tailor sheet
/// (web: `TailoredSample`). Collapsed behind a link until asked for; the link
/// can be opened while the sample is still loading.
class TailorSample extends StatelessWidget {
  const TailorSample({
    super.key,
    required this.shown,
    required this.loading,
    required this.sample,
    required this.onShow,
  });

  final bool shown;
  final bool loading;
  final ApplySample? sample;
  final VoidCallback onShow;

  bool get _hasSample => sample?.hasContent ?? false;

  @override
  Widget build(BuildContext context) {
    final style = AppText.bodyMedium.copyWith(color: AppColors.subtle);
    if (!shown) {
      if (!loading && !_hasSample) return Text(kSampleFallback, style: style);
      return Align(
        alignment: Alignment.centerLeft,
        child: TextButton(
          style: TextButton.styleFrom(padding: EdgeInsets.zero),
          onPressed: onShow,
          child: const Text(
            kSampleLink,
            style: TextStyle(decoration: TextDecoration.underline),
          ),
        ),
      );
    }
    if (!_hasSample) {
      return Text(loading ? kSampleLoading : kSampleFallback, style: style);
    }
    final data = sample!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(kSampleIntro, style: style),
        if (data.about.isNotEmpty) _Block(title: 'About', lines: [data.about]),
        if (data.relevant.isNotEmpty)
          _Block(
            title: 'Relevant Experience',
            lines: [for (final r in data.relevant) '• $r'],
          ),
      ],
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({required this.title, required this.lines});

  final String title;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: AppSpacing.xs),
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.primaryTint,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title,
                style: AppText.labelLarge.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                'Customised',
                style: AppText.bodySmall.copyWith(color: AppColors.primaryDark),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxs),
          for (final l in lines) Text(l, style: AppText.bodyMedium),
        ],
      ),
    );
  }
}
