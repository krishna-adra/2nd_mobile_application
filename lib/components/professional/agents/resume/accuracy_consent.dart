import 'package:flutter/material.dart';

import '../../../../json/professional/resume_builder_json.dart';
import '../../../../stylesheet/app_text.dart';

/// The accuracy approval ticked before a resume is created or downloaded: one
/// wording everywhere (web `AccuracyConsent`).
class AccuracyConsent extends StatelessWidget {
  const AccuracyConsent({
    super.key,
    required this.data,
    required this.checked,
    required this.onChanged,
  });

  final ResumeBuilderJson data;
  final bool checked;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        value: checked,
        onChanged: (v) => onChanged(v ?? false),
        title: Text(data.approvalWording, style: AppText.bodyMedium),
      ),
      Text(data.approvalNote, style: AppText.bodySmall),
    ],
  );
}
