import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/professional/agents/agents_routes.dart';
import '../../../config/cdn_url.dart';
import '../../../json/professional/resume_builder_json.dart';
import '../../../models/professional/resume_builder/generated_resume.dart';
import '../../../store/professional/profile_resume_store.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../utils/download_trigger.dart';
import '../../../utils/toast.dart';
import 'resume_tab_parts.dart';

const String kNaviResumeEmpty =
    'You have not generated a resume with Navi yet.';
const String kNaviPlainTextHint =
    'Use the plain-text copy for job sites that ask you to paste your resume.';
const String kNaviReplacedNote = 'Replaced each time you generate a new one';

/// "2C Resume" tab: the resume Navi generated, with a download button per
/// format (web `NaviResumeCard`). Nothing shows while it loads.
class NaviResumeTab extends StatelessWidget {
  const NaviResumeTab({super.key});

  Future<void> _openNavi(BuildContext context) async {
    final store = context.read<ProfileResumeStore>();
    await Navigator.pushNamed(context, AgentsRoutes.resumeBuilder);
    if (context.mounted) unawaited(store.loadGenerated());
  }

  Future<void> _download(BuildContext context, String format) async {
    final store = context.read<ProfileResumeStore>();
    final error = await store.downloadGenerated(
      format,
      save: (path) async {
        if (!context.mounted) return;
        final url = resolveCdnUrl(path);
        if (url == null) {
          showToast(context, kResumeLoadFailed);
          return;
        }
        await runUrlDownload(context, url);
      },
    );
    if (error != null && context.mounted) showToast(context, error);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<ProfileResumeStore>();
    final resume = store.generated;
    if (resume == null) return const SizedBox.shrink();
    if (!resume.exists) {
      return _Empty(onBuild: () => _openNavi(context));
    }
    return FutureBuilder<ResumeBuilderJson>(
      future: ResumeBuilderJson.load(),
      builder: (context, snap) => _Loaded(
        resume: resume,
        labels: snap.data?.downloadFormats ?? const {},
        busyFormat: store.downloadFormat,
        onDownload: (format) => _download(context, format),
        onUpdate: () => _openNavi(context),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.onBuild});

  final VoidCallback onBuild;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(kNaviResumeEmpty, style: AppText.bodyMedium),
      ResumeLink(label: 'Build it with Navi', onTap: onBuild),
    ],
  );
}

class _Loaded extends StatelessWidget {
  const _Loaded({
    required this.resume,
    required this.labels,
    required this.busyFormat,
    required this.onDownload,
    required this.onUpdate,
  });

  final GeneratedResume resume;
  final Map<String, String> labels;
  final String busyFormat;
  final ValueChanged<String> onDownload;
  final VoidCallback onUpdate;

  @override
  Widget build(BuildContext context) {
    final busy = busyFormat.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ResumePdfBadge(),
        const SizedBox(height: AppSpacing.sm),
        Text(
          resume.name,
          style: AppText.bodyMedium.copyWith(fontWeight: FontWeight.w700),
        ),
        if (resume.date.isNotEmpty)
          Text('Generated on ${resume.dateLabel}', style: AppText.bodySmall),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          width: double.infinity,
          child: ResumeDownloadButton(
            label: 'Download PDF',
            isPrimary: true,
            isBusy: busy && busyFormat == 'pdf',
            onPressed: busy ? null : () => onDownload('pdf'),
          ),
        ),
        if (resume.otherFormats.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final format in resume.otherFormats)
                ResumeDownloadButton(
                  label: 'Download ${labels[format] ?? format}',
                  isBusy: busy && busyFormat == format,
                  onPressed: busy ? null : () => onDownload(format),
                ),
            ],
          ),
        ],
        if (resume.hasPlainText)
          const Padding(
            padding: EdgeInsets.only(top: AppSpacing.sm),
            child: Text(kNaviPlainTextHint, style: AppText.bodySmall),
          ),
        const ResumeTabNote(kNaviReplacedNote),
        ResumeLink(label: 'Update with Navi', onTap: onUpdate),
      ],
    );
  }
}
