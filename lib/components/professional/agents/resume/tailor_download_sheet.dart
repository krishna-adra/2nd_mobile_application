import 'package:flutter/material.dart';

import '../../../../json/professional/resume_builder_json.dart';
import '../../../../models/professional/resume_builder/resume_file_name.dart';
import '../../../../models/professional/resume_builder/tailor_models.dart';
import '../../../../services/api/api_exception.dart';
import '../../../../services/professional/resume_tailor_service.dart';
import '../../../../stylesheet/app_colors.dart';
import '../../../../stylesheet/app_spacing.dart';
import '../../../../stylesheet/app_text.dart';
import 'accuracy_consent.dart';
import 'resume_button.dart';

/// Customised resume download: name the file, confirm it is accurate, then
/// create the file in the chosen look. Pops with the [TailorDownload] (web
/// `Resume_builder_tailor_download`). The web offers only the PDF; the app
/// offers every format of `download_formats` (PDF, Word, Plain text).
class TailorDownloadSheet extends StatefulWidget {
  const TailorDownloadSheet({
    super.key,
    required this.data,
    required this.service,
    required this.versionId,
    required this.template,
    required this.defaultFileName,
    required this.targetTitle,
    this.fileNameIsFinal = false,
  });

  final ResumeBuilderJson data;
  final ResumeTailorService service;
  final String versionId;
  final String template;
  final String defaultFileName;
  final String targetTitle;

  /// [defaultFileName] is already the saved name (the profile page), so it is
  /// not rebuilt as Name_Resume_Job_Title.
  final bool fileNameIsFinal;

  static Future<TailorDownload?> show(
    BuildContext context, {
    required ResumeBuilderJson data,
    required ResumeTailorService service,
    required String versionId,
    required String template,
    required String defaultFileName,
    required String targetTitle,
    bool fileNameIsFinal = false,
  }) => showModalBottomSheet<TailorDownload>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.white,
    builder: (_) => TailorDownloadSheet(
      data: data,
      service: service,
      versionId: versionId,
      template: template,
      defaultFileName: defaultFileName,
      targetTitle: targetTitle,
      fileNameIsFinal: fileNameIsFinal,
    ),
  );

  @override
  State<TailorDownloadSheet> createState() => _TailorDownloadSheetState();
}

class _TailorDownloadSheetState extends State<TailorDownloadSheet> {
  late final TextEditingController _name = TextEditingController(
    text: widget.fileNameIsFinal
        ? widget.defaultFileName
        : tailoredFileName(widget.defaultFileName, widget.targetTitle),
  );
  bool _checked = false;
  bool _busy = false;
  String _format = '';
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _download(String format) async {
    setState(() {
      _busy = true;
      _format = format;
      _error = null;
    });
    try {
      final result = await widget.service.download(
        versionId: widget.versionId,
        template: widget.template,
        format: format,
        fileName: _name.text.trim(),
      );
      if (mounted) Navigator.of(context).pop(result.withFormat(format));
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = e.message;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.gutter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Your resume is ready!', style: AppText.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          const Text(
            'Please review your resume before downloading.',
            style: AppText.bodyLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          const Text('Name your resume', style: AppText.titleSmall),
          const SizedBox(height: 4),
          TextField(
            controller: _name,
            maxLength: 80,
            enabled: !_busy,
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              hintText: tailoredFileName(
                'Your_Name',
                widget.targetTitle.isEmpty ? 'Job_Title' : widget.targetTitle,
              ),
            ),
          ),
          const Text(
            "Type only the name, for example Priya_Sharma_Resume_Product_Manager. Don't add .pdf or .docx; it's added for you.",
            style: AppText.bodySmall,
          ),
          const SizedBox(height: 8),
          AccuracyConsent(
            data: widget.data,
            checked: _checked,
            onChanged: (v) => setState(() => _checked = v),
          ),
          if (_error != null)
            Text(
              _error!,
              style: AppText.bodySmall.copyWith(color: AppColors.error),
            ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 8,
            children: [
              ResumeButton(
                label: 'Cancel',
                onPressed: _busy ? null : () => Navigator.of(context).pop(),
              ),
              for (final entry in widget.data.downloadFormats.entries)
                ResumeButton(
                  label: entry.value,
                  isPrimary: entry.key == 'pdf',
                  isBusy: _busy && _format == entry.key,
                  onPressed: _checked && !_busy
                      ? () => _download(entry.key)
                      : null,
                ),
            ],
          ),
        ],
      ),
    ),
  );
}
