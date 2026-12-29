import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../json/professional/resume_builder_json.dart';
import '../../../public/app_icons.dart';
import '../../../store/professional/profile_resume_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';
import 'private_details_sheet.dart';

/// Private Profile Details at the foot of the profile: notice period and pay
/// range, visible only to the professional (web `PrivateProfileDetailsCard`).
/// Edit is disabled while it loads and opens [PrivateDetailsSheet]; the card
/// reloads after a save.
class PrivateDetailsCard extends StatefulWidget {
  const PrivateDetailsCard({super.key});

  @override
  State<PrivateDetailsCard> createState() => _PrivateDetailsCardState();
}

class _PrivateDetailsCardState extends State<PrivateDetailsCard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ProfileResumeStore>().loadDetails();
    });
  }

  Future<void> _edit() async {
    final store = context.read<ProfileResumeStore>();
    final data = await ResumeBuilderJson.load();
    if (!mounted) return;
    // The store reloads the card itself after a successful save.
    await PrivateDetailsSheet.show(context, data: data, details: store.details);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<ProfileResumeStore>();
    final details = store.details;
    final pay = details?.payText ?? '';
    final notice = details?.noticePeriod ?? '';
    return SurfaceCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const ExcludeSemantics(
                child: Icon(AppIcons.lock, size: 22, color: AppColors.primary),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Semantics(
                  header: true,
                  child: const Text(
                    'Private Profile Details',
                    style: AppText.titleSmall,
                  ),
                ),
              ),
              OutlinedButton.icon(
                onPressed: store.isDetailsLoading ? null : _edit,
                icon: const Icon(AppIcons.edit, size: 18),
                label: const Text('Edit'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(44, 44),
                  foregroundColor: AppColors.ink,
                  side: const BorderSide(color: AppColors.borderStrong),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (store.isDetailsLoading)
            const Text('Loading...', style: AppText.bodyMedium)
          else ...[
            _Line(
              label: 'Notice Period',
              value: notice.isEmpty ? kNotAddedYet : notice,
            ),
            const SizedBox(height: AppSpacing.xs),
            _Line(label: 'Pay Range', value: pay.isEmpty ? kNotAddedYet : pay),
            const SizedBox(height: AppSpacing.xs),
            const Text(kPrivateNote, style: AppText.bodySmall),
          ],
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        TextSpan(text: '$label : '),
        TextSpan(
          text: value,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ],
    ),
    style: AppText.bodyMedium,
  );
}
