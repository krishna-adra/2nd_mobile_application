import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/professional/education.dart';
import '../../../store/professional/profile_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../utils/toast.dart';
import '../../../validate/professional/profile_validators.dart';
import '../../../validate/common/validators.dart';
import '../../common/fields/location_field.dart';
import 'confirm_delete.dart';
import 'month_field.dart';
import 'profile_sheet.dart';
import 'profile_text_field.dart';
import 'sheet_footer.dart';
import '../../common/fields/field_requirement.dart';

/// Add or edit one education entry (web `professional_profile_education_add`).
/// Pass [education] to edit it; a new entry also offers "Save & add another".
class EditEducationSheet extends StatefulWidget {
  const EditEducationSheet({super.key, this.education});

  final Education? education;

  @override
  State<EditEducationSheet> createState() => _EditEducationSheetState();
}

class _EditEducationSheetState extends State<EditEducationSheet> {
  late final _degree = TextEditingController(
    text: widget.education?.degreeLevel,
  );
  late final _field = TextEditingController(
    text: widget.education?.specialisation,
  );
  late final _school = TextEditingController(
    text: widget.education?.instituteName,
  );
  late final _location = TextEditingController(
    text: widget.education?.instituteLocation,
  );
  late String _start = widget.education?.startDate ?? '';
  late String _end = widget.education?.endDate ?? '';
  FormErrors _errors = const {};
  bool _busy = false;
  bool _deleting = false;

  bool get _isEdit => widget.education != null;

  List<TextEditingController> get _controllers => [
    _degree,
    _field,
    _school,
    _location,
  ];

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  Map<String, dynamic> _payload() => {
    'degree_level': _degree.text.trim(),
    'specialisation': _field.text.trim(),
    'institute_name': _school.text.trim(),
    'institute_location': _location.text.trim(),
    'start_date': _start,
    'end_date': _end,
    if (_isEdit) 'education_id': widget.education!.id,
  };

  /// Validates and saves. Returns true when the entry was stored.
  Future<bool> _submit() async {
    final p = _payload();
    final errors = validateEducation(
      degreeLevel: p['degree_level'] as String,
      specialisation: p['specialisation'] as String,
      instituteName: p['institute_name'] as String,
      instituteLocation: p['institute_location'] as String,
      startDate: _start,
      endDate: _end,
    );
    setState(() => _errors = errors);
    if (errors.isNotEmpty) return false;
    setState(() => _busy = true);
    final error = await context.read<ProfileStore>().saveEducation(p);
    if (!mounted) return false;
    setState(() => _busy = false);
    if (error != null) showToast(context, error);
    return error == null;
  }

  Future<void> _save() async {
    if (await _submit() && mounted) Navigator.pop(context);
  }

  Future<void> _saveAndAddAnother() async {
    if (!await _submit() || !mounted) return;
    for (final c in _controllers) {
      c.clear();
    }
    setState(() {
      _start = '';
      _end = '';
    });
  }

  Future<void> _delete() async {
    if (!await confirmDelete(context, what: 'education') || !mounted) return;
    setState(() => _deleting = true);
    final error = await context.read<ProfileStore>().deleteEducation(
      widget.education!.id,
    );
    if (!mounted) return;
    setState(() => _deleting = false);
    if (error == null) {
      Navigator.pop(context);
    } else {
      showToast(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ProfileSheet(
      title: _isEdit ? 'Edit education' : 'Add education',
      footer: SheetFooter(
        primaryLabel: _isEdit ? 'Update' : 'Save',
        onPrimary: _save,
        secondaryLabel: _isEdit ? 'Delete' : 'Save & add another',
        onSecondary: _isEdit ? _delete : _saveAndAddAnother,
        secondaryColor: _isEdit ? AppColors.error : AppColors.ink,
        isBusy: _busy || _deleting,
        isSecondaryBusy: _deleting,
      ),
      children: [
        ProfileTextField(
          controller: _degree,
          label: 'Degree',
          requirement: FieldRequirement.required,
          hint: 'Enter your degree',
          errorText: _errors['degree_level'],
          textCapitalization: TextCapitalization.words,
        ),
        ProfileTextField(
          controller: _field,
          label: 'Field of study',
          requirement: FieldRequirement.required,
          hint: 'Enter your field of study',
          errorText: _errors['specialisation'],
          textCapitalization: TextCapitalization.words,
        ),
        ProfileTextField(
          controller: _school,
          label: 'School',
          requirement: FieldRequirement.required,
          hint: 'Enter your school name',
          errorText: _errors['institute_name'],
          textCapitalization: TextCapitalization.words,
        ),
        LocationField(
          label: 'Location',
          requirement: FieldRequirement.required,
          hint: 'Enter a location',
          value: _location.text,
          errorText: _errors['institute_location'],
          onSelected: (place) => setState(() => _location.text = place.city),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: MonthField(
                label: 'Start',
                requirement: FieldRequirement.required,
                value: _start,
                errorText: _errors['start_date'],
                onChanged: (v) => setState(() => _start = v),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: MonthField(
                label: 'End',
                requirement: FieldRequirement.required,
                value: _end,
                errorText: _errors['end_date'],
                onChanged: (v) => setState(() => _end = v),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
