import 'package:flutter/material.dart';

import '../../../../json/professional/resume_builder_json.dart';
import '../../../../stylesheet/app_colors.dart';
import '../../../../stylesheet/app_spacing.dart';
import '../../../../stylesheet/app_text.dart';
import 'accuracy_consent.dart';
import 'resume_button.dart';

/// "Finish and download": confirm the resume is accurate and name the file
/// before it is created. Pops with true once [onCreate] reported `done`.
class ResumeCompleteConfirmSheet extends StatefulWidget {
  const ResumeCompleteConfirmSheet({
    super.key,
    required this.data,
    required this.defaultFileName,
    required this.hasGenerated,
    required this.onCreate,
  });

  final ResumeBuilderJson data;
  final String defaultFileName;
  final bool hasGenerated;

  /// Creates the resume with `{accuracy_confirmed, file_name}`; returns the status.
  final Future<String> Function(Map<String, dynamic> params) onCreate;

  static Future<bool?> show(
    BuildContext context, {
    required ResumeBuilderJson data,
    required String defaultFileName,
    required bool hasGenerated,
    required Future<String> Function(Map<String, dynamic>) onCreate,
  }) => showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.white,
    builder: (_) => ResumeCompleteConfirmSheet(
      data: data,
      defaultFileName: defaultFileName,
      hasGenerated: hasGenerated,
      onCreate: onCreate,
    ),
  );

  @override
  State<ResumeCompleteConfirmSheet> createState() =>
      _ResumeCompleteConfirmSheetState();
}

class _ResumeCompleteConfirmSheetState
    extends State<ResumeCompleteConfirmSheet> {
  late final TextEditingController _name = TextEditingController(
    text: widget.defaultFileName,
  );
  bool _checked = false;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    setState(() => _busy = true);
    final status = await widget.onCreate({
      'accuracy_confirmed': true,
      'file_name': _name.text.trim(),
    });
    if (!mounted) return;
    if (status == 'done') {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _busy = false);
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
          const Text('File name', style: AppText.titleSmall),
          const SizedBox(height: 4),
          TextField(
            controller: _name,
            maxLength: 60,
            enabled: !_busy,
            decoration: const InputDecoration(border: OutlineInputBorder()),
          ),
          const Text(
            'Type only the name, for example Priya_Sharma_Resume. Do not type an extension such as .pdf or .docx; it is added for you.',
            style: AppText.bodySmall,
          ),
          if (widget.hasGenerated) ...[
            const SizedBox(height: 8),
            const Text(
              'Your current 2C Resume will be replaced by this one.',
              style: AppText.bodySmall,
            ),
          ],
          const SizedBox(height: 8),
          AccuracyConsent(
            data: widget.data,
            checked: _checked,
            onChanged: (v) => setState(() => _checked = v),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ResumeButton(
                label: 'Cancel',
                onPressed: _busy
                    ? null
                    : () => Navigator.of(context).pop(false),
              ),
              const SizedBox(width: 8),
              ResumeButton(
                label: 'Create my resume',
                isPrimary: true,
                isBusy: _busy,
                onPressed: _checked ? _create : null,
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

/// The resume was created: go to the Profile, or stay in the chat.
class ResumeCompleteSuccessSheet extends StatelessWidget {
  const ResumeCompleteSuccessSheet({super.key, required this.isSeparate});

  final bool isSeparate;

  static Future<String?> show(
    BuildContext context, {
    required bool isSeparate,
  }) => showModalBottomSheet<String>(
    context: context,
    backgroundColor: AppColors.white,
    builder: (_) => ResumeCompleteSuccessSheet(isSeparate: isSeparate),
  );

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.gutter),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle_rounded,
            color: AppColors.success,
            size: 40,
          ),
          const SizedBox(height: 8),
          Text(
            isSeparate
                ? 'Your resume has been created as a PDF, a Word file and plain text. It is saved as your 2C Resume, and your Career Profile was not changed.'
                : 'Your resume has been created as a PDF, a Word file and plain text, and your profile is saved.',
            style: AppText.bodyLarge,
          ),
          const SizedBox(height: 8),
          const Text(
            'View and download it on your Profile page.',
            style: AppText.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ResumeButton(
                label: 'Go to my Profile',
                isPrimary: true,
                onPressed: () => Navigator.of(context).pop('profile'),
              ),
              ResumeButton(
                label: 'Stay in the chat',
                onPressed: () => Navigator.of(context).pop('stay'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
