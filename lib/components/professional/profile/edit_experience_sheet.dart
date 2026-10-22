import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/professional/experience.dart';
import '../../../store/professional/profile_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';
import '../../../utils/toast.dart';
import '../../../validate/professional/profile_validators.dart';
import '../../../validate/common/validators.dart';
import '../../auth/labeled_checkbox.dart';
import '../../common/fields/location_field.dart';
import 'confirm_delete.dart';
import 'month_field.dart';
import 'profile_sheet.dart';
import 'profile_text_field.dart';
import 'sheet_footer.dart';
import '../../common/fields/field_requirement.dart';

const int _kMaxDescription = 900;

/// Add or edit one experience (web `professional_profile_experience_add`).
/// Pass [experience] to edit it; a new entry also offers "Save & add another".
class EditExperienceSheet extends StatefulWidget {
  const EditExperienceSheet({super.key, this.experience});

  final Experience? experience;

  @override
  State<EditExperienceSheet> createState() => _EditExperienceSheetState();
}

class _EditExperienceSheetState extends State<EditExperienceSheet> {
  late final _title = TextEditingController(text: widget.experience?.jobTitle);
  late final _company = TextEditingController(
    text: widget.experience?.companyName,
  );
  late final _location = TextEditingController(
    text: widget.experience?.location,
  );
  late final _description = TextEditingController(
    text: widget.experience?.description,
  );
  late String _start = widget.experience?.startDate ?? '';
  late String _end = widget.experience == null || widget.experience!.isCurrent
      ? ''
      : widget.experience!.endDate;
  late bool _isCurrent = widget.experience?.isCurrent ?? false;
  FormErrors _errors = const {};
  bool _busy = false;
  bool _deleting = false;

  bool get _isEdit => widget.experience != null;

  @override
  void dispose() {
    for (final c in [_title, _company, _location, _description]) {
      c.dispose();
    }
    super.dispose();
  }

  Map<String, dynamic> _payload() => {
    'job_title': _title.text.trim(),
    'company_name': _company.text.trim(),
    'job_location': _location.text.trim(),
    'start_date': _start,
    'end_date': _isCurrent ? kPresent : _end,
    'end_date_checkbox': _isCurrent,
    'job_description': _description.text.trim().isEmpty
        ? ' '
        : _description.text.trim(),
    if (_isEdit) 'experience_id': widget.experience!.id,
  };

  /// Validates and saves. Returns true when the entry was stored.
  Future<bool> _submit() async {
    final payload = _payload();
    final errors = validateExperience(
      jobTitle: payload['job_title'] as String,
      companyName: payload['company_name'] as String,
      jobLocation: payload['job_location'] as String,
      startDate: _start,
      endDate: _end,
      isCurrent: _isCurrent,
    );
    setState(() => _errors = errors);
    if (errors.isNotEmpty) return false;
    setState(() => _busy = true);
    final error = await context.read<ProfileStore>().saveExperience(payload);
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
    for (final c in [_title, _company, _location, _description]) {
      c.clear();
    }
    setState(() {
      _start = '';
      _end = '';
      _isCurrent = false;
    });
  }

  Future<void> _delete() async {
    if (!await confirmDelete(context, what: 'experience') || !mounted) return;
    setState(() => _deleting = true);
    final error = await context.read<ProfileStore>().deleteExperience(
      widget.experience!.id,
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
      title: _isEdit ? 'Edit experience' : 'Add experience',
      footer: SheetFooter(
        primaryLabel: 'Save',
        onPrimary: _save,
        secondaryLabel: _isEdit ? 'Delete' : 'Save & add another',
        onSecondary: _isEdit ? _delete : _saveAndAddAnother,
        secondaryColor: _isEdit ? AppColors.error : AppColors.ink,
        isBusy: _busy || _deleting,
        isSecondaryBusy: _deleting,
      ),
      children: [
        ProfileTextField(
          controller: _title,
          label: 'Job title',
          requirement: FieldRequirement.required,
          errorText: _errors['job_title'],
          textCapitalization: TextCapitalization.words,
        ),
        ProfileTextField(
          controller: _company,
          label: 'Company',
          requirement: FieldRequirement.required,
          errorText: _errors['company_name'],
          textCapitalization: TextCapitalization.words,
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
                requirement: _isCurrent
                    ? FieldRequirement.none
                    : FieldRequirement.required,
                value: _isCurrent ? kPresent : _end,
                isEnabled: !_isCurrent,
                errorText: _errors['end_date'],
                onChanged: (v) => setState(() => _end = v),
              ),
            ),
          ],
        ),
        LocationField(
          label: 'Location',
          requirement: FieldRequirement.required,
          hint: 'City',
          value: _location.text,
          errorText: _errors['job_location'],
          onSelected: (place) => setState(() => _location.text = place.city),
        ),
        LabeledCheckbox(
          value: _isCurrent,
          label: 'I currently work here',
          labelStyle: AppText.bodyMedium.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.ink,
          ),
          onChanged: (v) => setState(() => _isCurrent = v),
        ),
        ProfileTextField(
          controller: _description,
          label: 'Description',
          requirement: FieldRequirement.optional,
          hint: 'Describe what you did',
          maxLines: 4,
          maxLength: _kMaxDescription,
          keyboardType: TextInputType.multiline,
          textInputAction: TextInputAction.newline,
          textCapitalization: TextCapitalization.sentences,
        ),
      ],
    );
  }
}
