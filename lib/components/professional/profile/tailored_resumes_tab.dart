import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/professional/agents/agents_routes.dart';
import '../../../config/cdn_url.dart';
import '../../../json/professional/resume_builder_json.dart';
import '../../../models/professional/resume_builder/tailor_models.dart';
import '../../../public/app_icons.dart';
import '../../../store/professional/profile_resume_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../utils/download_trigger.dart';
import '../../../utils/toast.dart';
import '../agents/resume/tailor_download_sheet.dart';
import 'resume_tab_parts.dart';

const String kTailoredEmpty =
    'You have no customised resumes yet. Navi can customise your resume for a job description, a job title or a job on 2ndCareers.';
const String kTailoredNote =
    'You can keep 2 customised resumes. A new one replaces one you choose.';

/// "Customised Resume" tab: up to two resumes Navi customised for a job, each
/// with a download that first asks for the accuracy check (web
/// `TailoredResumesCard`). Nothing shows while it loads.
class TailoredResumesTab extends StatelessWidget {
  const TailoredResumesTab({super.key});

  Future<void> _openNavi(BuildContext context) async {
    final store = context.read<ProfileResumeStore>();
    await Navigator.pushNamed(context, AgentsRoutes.resumeBuilder);
    if (context.mounted) unawaited(store.loadTailored());
  }

  Future<void> _download(BuildContext context, TailoredVersion version) async {
    final data = await ResumeBuilderJson.load();
    if (!context.mounted) return;
    final result = await TailorDownloadSheet.show(
      context,
      data: data,
      service: context.read<ProfileResumeStore>().tailorService,
      versionId: version.id,
      template: '',
      defaultFileName: version.fileName,
      targetTitle: version.title,
      fileNameIsFinal: version.fileName.isNotEmpty,
    );
    if (result == null || !context.mounted) return;
    final path = result.requestedPath;
    final url = path == null ? null : resolveCdnUrl(path);
    if (url == null) {
      showToast(context, kResumeLoadFailed);
      return;
    }
    await runUrlDownload(context, url);
  }

  @override
  Widget build(BuildContext context) {
    final versions = context.watch<ProfileResumeStore>().versions;
    if (versions == null) return const SizedBox.shrink();
    if (versions.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(kTailoredEmpty, style: AppText.bodyMedium),
          ResumeLink(
            label: 'Customise with Navi',
            onTap: () => _openNavi(context),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final version in versions)
          _Tile(
            version: version,
            onDownload: () => _download(context, version),
          ),
        const ResumeTabNote(kTailoredNote),
        ResumeLink(
          label: 'Customise for a job with Navi',
          onTap: () => _openNavi(context),
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.version, required this.onDownload});

  final TailoredVersion version;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Row(
      children: [
        const ResumePdfBadge(),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                version.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppText.bodyMedium.copyWith(fontWeight: FontWeight.w700),
              ),
              Text('Created on ${version.created}', style: AppText.bodySmall),
            ],
          ),
        ),
        Semantics(
          button: true,
          label: 'Download the resume customised for ${version.title}',
          excludeSemantics: true,
          onTap: onDownload,
          child: Tooltip(
            message: 'Download',
            child: IconButton(
              onPressed: onDownload,
              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              icon: const Icon(AppIcons.download, color: AppColors.primary),
            ),
          ),
        ),
      ],
    ),
  );
}
