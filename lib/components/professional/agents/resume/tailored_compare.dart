import 'dart:convert';

import 'package:flutter/material.dart';

import '../../../../json/professional/resume_builder_json.dart';
import '../../../../models/professional/resume_builder/resume_compare.dart';
import '../../../../models/professional/resume_builder/tailor_models.dart';
import '../../../../stylesheet/app_spacing.dart';
import '../../../../stylesheet/app_text.dart';
import 'profile_compare.dart';
import 'tailored_panel.dart';

/// Compare view of the customised resume tab: every section as it was when
/// the customised resume was ready (Before) next to what it is now (After).
/// "Keep original" puts back the profile section the customised one is built
/// from (web `TailoredCompare`).
class TailoredCompare extends StatefulWidget {
  const TailoredCompare({
    super.key,
    required this.original,
    required this.view,
    required this.profile,
    required this.profileOriginal,
    required this.data,
    required this.onRestore,
    this.onDownload,
  });

  final TailorView? original;
  final TailorView view;
  final Map<String, dynamic>? profile;
  final Map<String, dynamic>? profileOriginal;
  final ResumeBuilderJson data;
  final Future<String?> Function(Map<String, dynamic> params) onRestore;
  final VoidCallback? onDownload;

  @override
  State<TailoredCompare> createState() => _TailoredCompareState();
}

class _TailoredCompareState extends State<TailoredCompare> {
  String _restoring = '';

  // Customised sections shown from the profile itself.
  static const _profileSections = ['education'];

  String _value(TailorView v, List<String> fields) =>
      jsonEncode([for (final f in fields) v.raw[f]]);

  bool _hasContent(TailorView v, List<String> fields) => fields.any((f) {
    final value = v.raw[f];
    return value is List
        ? value.isNotEmpty
        : (value != null && value != '' && value != false);
  });

  Future<void> _keepOriginal(CompareSectionInfo section) async {
    setState(() => _restoring = section.key);
    final error = await widget.onRestore({
      'section': section.profileSection,
      'restore':
          originalOfSection(section.profileSection!, widget.profileOriginal) ??
          const [],
    });
    if (!mounted) return;
    setState(() => _restoring = '');
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final original = widget.original;
    final view = widget.view;
    if (original == null) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.gutter),
        child: Text(
          'The original customised resume is not available to compare yet.',
          style: AppText.bodyMedium,
        ),
      );
    }
    // A finished customised resume is a set of page images: no sections.
    if (view.isPages) {
      return Column(
        children: [
          CompareRow(
            before: TailoredPanel(view: original, data: widget.data),
            afterTitle: const Text('After', style: AppText.bodyMedium),
            after: TailoredPanel(view: view, data: widget.data),
          ),
        ],
      );
    }
    final profileKeys = profileChangesFromOriginal(
      widget.profileOriginal,
      widget.profile,
    );
    final sections = widget.data.compareSections.where(
      (s) =>
          _hasContent(view, s.fields) ||
          _hasContent(original, s.fields) ||
          (_profileSections.contains(s.key) &&
              ((widget.profile?[s.key] as List?)?.isNotEmpty ?? false)),
    );
    return Column(
      children: [
        for (final s in sections)
          () {
            final profileSection = s.profileSection;
            // Sections made from the profile are changed only while the
            // profile differs from its original.
            final isChanged =
                profileSection != null &&
                    widget.profileOriginal != null &&
                    widget.profile != null
                ? isSectionChanged(
                    profileSection,
                    profileKeys,
                    widget.profileOriginal,
                    widget.profile,
                  )
                : _value(original, s.fields) != _value(view, s.fields);
            return CompareRow(
              before: TailoredPanel(
                view: original,
                data: widget.data,
                show: [s.key],
                profile: widget.profileOriginal,
              ),
              afterTitle: CompareAfterTitle(
                label: 'After',
                isChanged: isChanged,
                canRestore:
                    profileSection != null && widget.profileOriginal != null,
                isRestoring: _restoring == s.key,
                isBusy: _restoring.isNotEmpty,
                onKeepOriginal: () => _keepOriginal(s),
              ),
              after: TailoredPanel(
                view: view,
                data: widget.data,
                before: original,
                show: [s.key],
                profile: widget.profile,
                profileBefore: widget.profileOriginal,
                profileKeys: profileKeys,
              ),
            );
          }(),
      ],
    );
  }
}
