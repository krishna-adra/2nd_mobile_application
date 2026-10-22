import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../app/common/offline/network_error.dart';
import '../../../models/employer/pool_professional.dart';
import '../../../public/app_icons.dart';
import '../../../services/api/api_exception.dart';
import '../../../store/employer/pool_candidate_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../utils/external_link.dart';
import '../../../utils/share_link.dart';
import '../../common/skeleton/skeleton.dart';
import '../../common/skeleton/skeleton_box.dart';
import '../../professional/jobs/job_action_button.dart';

import '../common/employer_sheet.dart';

const double _kLinkBoxHeight = 52;
const double _kCopyButtonSize = 44;
const String _kEmailSubject = 'Professional profile on 2nd Careers';

/// "Share" sheet (board App-Emp-PoolShare): the public profile link with a
/// copy button. Email opens the mail app with the link in a new message and
/// More apps opens the system share sheet.
class PoolShareSheet extends StatefulWidget {
  const PoolShareSheet({super.key, required this.professional});

  final PoolProfessional professional;

  static Future<void> show(
    BuildContext context,
    PoolProfessional professional,
  ) {
    return EmployerSheet.show<void>(
      context,
      builder: (_) => PoolShareSheet(professional: professional),
    );
  }

  @override
  State<PoolShareSheet> createState() => _PoolShareSheetState();
}

class _PoolShareSheetState extends State<PoolShareSheet> {
  String? _link;
  String? _error;
  bool _copied = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _link = null;
      _error = null;
    });
    try {
      final link = await context.read<PoolCandidateStore>().shareLink(
        widget.professional,
      );
      if (mounted) setState(() => _link = link);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } on Object catch (e) {
      if (!isNetworkError(e)) rethrow;
      if (mounted) setState(() => _error = kOfflineMessage);
    }
  }

  Future<void> _copy() async {
    final link = _link;
    if (link == null || link.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: link));
    if (!mounted) return;
    setState(() => _copied = true);
  }

  void _email() {
    final link = _link;
    if (link != null && link.isNotEmpty) {
      openEmailApp(context, to: '', subject: _kEmailSubject, body: link);
    }
  }

  void _shareMore() {
    final link = _link;
    if (link != null && link.isNotEmpty) {
      shareText(context, link, subject: _kEmailSubject);
    }
  }

  @override
  Widget build(BuildContext context) {
    final link = _link;
    final canCopy = link != null && link.isNotEmpty;
    return EmployerSheet(
      title: 'Share',
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Copy link',
              style: AppText.labelLarge.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 6),
            _LinkBox(link: link, error: _error, onCopy: canCopy ? _copy : null),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: _load,
                  child: const Text('Try again'),
                ),
              ),
            ],
            if (_copied) ...[
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  const Icon(
                    AppIcons.checkCircle,
                    size: 16,
                    color: AppColors.success,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Link copied',
                    style: AppText.bodySmall.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.success,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: JobActionButton(
                    label: 'Email',
                    icon: AppIcons.mailOutline,
                    style: JobActionStyle.outline,
                    onPressed: canCopy ? _email : null,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: JobActionButton(
                    label: 'More apps',
                    icon: AppIcons.iosShare,
                    style: JobActionStyle.outline,
                    onPressed: canCopy ? _shareMore : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }
}

class _LinkBox extends StatelessWidget {
  const _LinkBox({
    required this.link,
    required this.error,
    required this.onCopy,
  });

  final String? link;
  final String? error;
  final VoidCallback? onCopy;

  @override
  Widget build(BuildContext context) {
    final Widget text;
    if (error != null) {
      text = Text(
        error!,
        style: AppText.bodyMedium.copyWith(color: AppColors.error),
      );
    } else if (link == null) {
      text = const Skeleton(
        label: 'Loading link',
        child: SkeletonBox(height: 14),
      );
    } else {
      text = Text(
        link!,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppText.bodyMedium.copyWith(color: AppColors.ink),
      );
    }
    return Container(
      height: _kLinkBoxHeight,
      padding: const EdgeInsets.only(left: 14, right: 4),
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(AppRadius.field),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(child: text),
          const SizedBox(width: AppSpacing.xs),
          Material(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(AppRadius.field),
            child: IconButton(
              tooltip: 'Copy link',
              onPressed: onCopy,
              constraints: const BoxConstraints.tightFor(
                width: _kCopyButtonSize,
                height: _kCopyButtonSize,
              ),
              icon: Icon(
                AppIcons.copy,
                size: 20,
                color: onCopy == null
                    ? AppColors.borderStrong
                    : AppColors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
