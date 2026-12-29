import 'package:flutter/material.dart';

import '../../../../json/professional/resume_builder_json.dart';
import '../../../../models/professional/resume_builder/resume_dates.dart';
import '../../../../stylesheet/app_colors.dart';
import '../../../../stylesheet/app_spacing.dart';
import '../../../../stylesheet/app_text.dart';
import '../../../../validate/professional/resume_builder_edit.dart';
import 'month_year_picker.dart';
import 'resume_button.dart';

/// Edits one profile section (or one Experience / Education entry) from the
/// Resume Builder panel. Saves through [onSave], which returns an error
/// message or null (web `ProfileInlineEdit`).
class ProfileEditSheet extends StatefulWidget {
  const ProfileEditSheet({
    super.key,
    required this.section,
    required this.entry,
    required this.profile,
    required this.data,
    required this.onSave,
  });

  final String section;
  final Map<String, dynamic>? entry;
  final Map<String, dynamic> profile;
  final ResumeBuilderJson data;
  final Future<String?> Function(Map<String, dynamic> payload) onSave;

  static Future<void> show(
    BuildContext context, {
    required String section,
    required Map<String, dynamic>? entry,
    required Map<String, dynamic> profile,
    required ResumeBuilderJson data,
    required Future<String?> Function(Map<String, dynamic>) onSave,
  }) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.white,
    builder: (_) => ProfileEditSheet(
      section: section,
      entry: entry,
      profile: profile,
      data: data,
      onSave: onSave,
    ),
  );

  @override
  State<ProfileEditSheet> createState() => _ProfileEditSheetState();
}

class _ProfileEditSheetState extends State<ProfileEditSheet> {
  late final Map<String, dynamic> _values = resumeEditValues(
    widget.section,
    widget.entry,
    widget.profile,
  );
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, MonthYear> _partial = {};
  Map<String, String> _errors = const {};
  String? _saveError;
  bool _saving = false;

  String get _section => widget.section;

  TextEditingController _c(String key) => _controllers.putIfAbsent(
    key,
    () => TextEditingController(text: (_values[key] ?? '').toString()),
  );

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  List<Map<String, dynamic>> get _rows =>
      ((_values['rows'] as List?) ?? const []).cast<Map<String, dynamic>>();

  Future<void> _save() async {
    for (final e in _controllers.entries) {
      _values[e.key] = e.value.text;
    }
    final errors = validateResumeEdit(_section, _values);
    if (errors.isNotEmpty) {
      setState(() => _errors = errors);
      return;
    }
    setState(() {
      _saving = true;
      _saveError = null;
    });
    final error = await widget.onSave(
      resumeEditPayload(_section, _values, widget.profile),
    );
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _saving = false;
        _saveError = error;
      });
    }
  }

  Widget _text(String key, String label, {int lines = 1}) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: TextField(
      controller: _c(key),
      minLines: lines,
      maxLines: lines == 1 ? 1 : lines + 3,
      decoration: InputDecoration(
        labelText: label,
        errorText: _errors[key],
        border: const OutlineInputBorder(),
      ),
    ),
  );

  Widget _month(String key, String label, {bool enabled = true}) {
    final value = _partial[key] ?? MonthYear.known(_values[key]);
    return MonthYearPicker(
      label: label,
      months: widget.data.months,
      value: value,
      enabled: enabled,
      onChanged: (v) => setState(() {
        _values[key] = v.hasDate ? v.yearMonth : '';
        _partial[key] = v; // keeps a half-picked date visible
      }),
    );
  }

  List<Widget> _fields() {
    switch (_section) {
      case 'about':
      case 'preferences':
        return [_text('text', widget.data.sectionNames[_section]!, lines: 6)];
      case 'skill':
        return [_text('skills', 'Skills (separated by commas)', lines: 3)];
      case 'experience':
        final current = _values['is_currently_working'] == true;
        return [
          _text('job_title', 'Job Title'),
          _text('company_name', 'Company Name'),
          _text('job_location', 'Location'),
          _month('start_date', 'Start Month & Year'),
          const SizedBox(height: 8),
          _month('end_date', 'End Month & Year', enabled: !current),
          if (_errors['end_date'] != null) _err(_errors['end_date']!),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: current,
            onChanged: (v) =>
                setState(() => _values['is_currently_working'] = v ?? false),
            title: const Text('I am currently working in this role'),
          ),
          _text('job_description', 'Description (Optional)', lines: 5),
        ];
      case 'education':
        final type = (_values['education_type'] ?? 'Degree').toString();
        final pursuing = _values['is_pursuing'] == true;
        final isCertificate = type != 'Degree';
        return [
          DropdownButtonFormField<String>(
            initialValue: type,
            decoration: const InputDecoration(
              labelText: 'Type',
              border: OutlineInputBorder(),
            ),
            items: [
              for (final t in widget.data.educationTypes)
                DropdownMenuItem(value: t, child: Text(t)),
            ],
            onChanged: (v) =>
                setState(() => _values['education_type'] = v ?? 'Degree'),
          ),
          const SizedBox(height: AppSpacing.sm),
          _text('degree_level', 'Degree / certificate / course name'),
          _text('specialisation', 'Specialisation'),
          _text('institute_name', 'Institute'),
          _text('institute_location', 'Location'),
          if (isCertificate) ...[
            _month('end_date', 'Issue date', enabled: !pursuing),
            const SizedBox(height: 8),
            _month('expiry_date', 'Expiry date (optional)', enabled: !pursuing),
            if (_errors['expiry_date'] != null) _err(_errors['expiry_date']!),
          ] else ...[
            _month('start_date', 'Start Month & Year'),
            const SizedBox(height: 8),
            _month('end_date', 'End Month & Year', enabled: !pursuing),
            if (_errors['end_date'] != null) _err(_errors['end_date']!),
          ],
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: pursuing,
            onChanged: (v) =>
                setState(() => _values['is_pursuing'] = v ?? false),
            title: Text(
              isCertificate ? 'Pursuing' : 'I am still pursuing this',
            ),
          ),
        ];
      case 'languages':
        return _rowEditor(
          addLabel: 'Add language',
          blank: {'language': '', 'level': ''},
          builder: (row) => [
            _rowField(row, 'language', 'Language'),
            DropdownButtonFormField<String>(
              initialValue: widget.data.languageLevels.contains(row['level'])
                  ? row['level'] as String
                  : null,
              hint: const Text('Level'),
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                isDense: true,
              ),
              items: [
                for (final l in widget.data.languageLevels)
                  DropdownMenuItem(value: l, child: Text(l)),
              ],
              onChanged: (v) => row['level'] = v ?? '',
            ),
          ],
        );
      case 'social_links':
        return [
          ..._rowEditor(
            addLabel: 'Add link',
            blank: {'title': '', 'url': ''},
            builder: (row) => [
              _rowField(row, 'title', 'Title'),
              const SizedBox(height: 6),
              _rowField(row, 'url', 'https://'),
            ],
          ),
          if (_errors['rows'] != null) _err(_errors['rows']!),
        ];
    }
    return const [];
  }

  Widget _err(String m) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Text(m, style: AppText.bodySmall.copyWith(color: AppColors.error)),
  );

  Widget _rowField(Map<String, dynamic> row, String key, String label) =>
      TextFormField(
        initialValue: (row[key] ?? '').toString(),
        decoration: InputDecoration(
          labelText: label,
          isDense: true,
          border: const OutlineInputBorder(),
        ),
        onChanged: (v) => row[key] = v,
      );

  List<Widget> _rowEditor({
    required String addLabel,
    required Map<String, dynamic> blank,
    required List<Widget> Function(Map<String, dynamic> row) builder,
  }) {
    final rows = _rows;
    return [
      for (var i = 0; i < rows.length; i++)
        Padding(
          key: ObjectKey(rows[i]),
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Column(children: builder(rows[i]))),
              IconButton(
                tooltip: 'Remove',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => setState(() => rows.removeAt(i)),
              ),
            ],
          ),
        ),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton(
          onPressed: () =>
              setState(() => rows.add(Map<String, dynamic>.of(blank))),
          child: Text(addLabel),
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.data.sectionNames[_section] ?? _section;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.gutter),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Edit $name', style: AppText.titleMedium),
            const SizedBox(height: AppSpacing.md),
            ..._fields(),
            if (_saveError != null) _err(_saveError!),
            const SizedBox(height: AppSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ResumeButton(
                  label: 'Cancel',
                  onPressed: _saving ? null : () => Navigator.of(context).pop(),
                ),
                const SizedBox(width: 8),
                ResumeButton(
                  label: 'Save',
                  isPrimary: true,
                  isBusy: _saving,
                  onPressed: _save,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
