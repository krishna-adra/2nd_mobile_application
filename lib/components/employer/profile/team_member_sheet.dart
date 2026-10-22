import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../json/employer/pool_profile_json.dart';
import '../../../models/employer/employer_org_profile.dart';
import '../../../models/employer/team_access.dart';
import '../../../models/employer/team_member_form.dart';
import '../../../store/employer/employer_profile_store.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../utils/toast.dart';
import '../../../validate/common/validators.dart';
import '../../common/fields/app_text_field.dart';
import '../common/employer_footer_buttons.dart';
import '../common/employer_sheet.dart';
import 'team_access_options.dart';
import 'team_phone_field.dart';
import '../../common/fields/field_requirement.dart';

/// "Add user" / "Edit user" sheet (board App-Emp-AddUser). Validates with the
/// web rules, then adds or updates through [EmployerProfileStore]. The email
/// of an existing user cannot change and the owner's access is not shown.
class TeamMemberSheet extends StatefulWidget {
  const TeamMemberSheet({
    super.key,
    required this.data,
    required this.viewer,
    this.member,
  });

  final PoolProfileJson data;
  final TeamViewer viewer;

  /// The person being edited; null adds a new one.
  final HiringMember? member;

  static Future<void> show(
    BuildContext context, {
    required PoolProfileJson data,
    required TeamViewer viewer,
    HiringMember? member,
  }) {
    return EmployerSheet.show<void>(
      context,
      builder: (_) =>
          TeamMemberSheet(data: data, viewer: viewer, member: member),
    );
  }

  @override
  State<TeamMemberSheet> createState() => _TeamMemberSheetState();
}

class _TeamMemberSheetState extends State<TeamMemberSheet> {
  late final TeamMemberForm _initial = widget.member == null
      ? const TeamMemberForm()
      : TeamMemberForm.fromMember(widget.member!);
  late final _first = TextEditingController(text: _initial.firstName);
  late final _last = TextEditingController(text: _initial.lastName);
  late final _designation = TextEditingController(text: _initial.designation);
  late final _phone = TextEditingController(text: _initial.phone);
  late final _email = TextEditingController(text: _initial.email);
  late String _code = _initial.countryCode;
  late String _access = _initial.access;
  FormErrors _errors = const {};
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_first, _last, _designation, _phone, _email]) {
      c.dispose();
    }
    super.dispose();
  }

  TeamMemberForm _form() => TeamMemberForm(
    userId: _initial.userId,
    firstName: _first.text,
    lastName: _last.text,
    designation: _designation.text,
    countryCode: _code,
    phone: _phone.text,
    email: _email.text,
    access: _access,
  );

  Future<void> _save() async {
    final form = _form();
    final errors = form.validate();
    setState(() => _errors = errors);
    if (errors.isNotEmpty) return;
    final store = context.read<EmployerProfileStore>();
    setState(() => _saving = true);
    final error = form.isEdit
        ? await store.updateMember(form.toPayload(), isOwner: form.isOwner)
        : await store.addMember(form.toPayload());
    if (!mounted) return;
    setState(() => _saving = false);
    if (error != null) {
      showToast(context, error);
      return;
    }
    showToast(
      context,
      form.isEdit ? 'Details updated' : 'Team member added successfully.',
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isOwner = _initial.isOwner;
    const gap = SizedBox(height: AppSpacing.sm);
    return EmployerSheet(
      title: _initial.isEdit ? 'Edit user' : 'Add user',
      footer: EmployerFooterButtons(
        primaryLabel: _saving ? 'Saving...' : 'Save',
        isLoading: _saving,
        onPrimary: _save,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _first,
                    label: 'First name',
                    requirement: FieldRequirement.required,
                    hint: 'Enter first name',
                    errorText: _errors['first_name'],
                    autofillHints: const [AutofillHints.givenName],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppTextField(
                    controller: _last,
                    label: 'Last name',
                    requirement: FieldRequirement.required,
                    hint: 'Enter last name',
                    errorText: _errors['last_name'],
                    autofillHints: const [AutofillHints.familyName],
                  ),
                ),
              ],
            ),
            gap,
            AppTextField(
              controller: _designation,
              label: 'Designation',
              requirement: FieldRequirement.required,
              hint: 'Tell us more about the role',
              errorText: _errors['designation'],
            ),
            gap,
            TeamPhoneField(
              codes: widget.data.dialCodes,
              code: _code,
              controller: _phone,
              errorText: _errors['phone_number'] ?? _errors['country_code'],
              onCodeChanged: (code) => setState(() => _code = code),
            ),
            gap,
            AppTextField(
              controller: _email,
              label: 'Email ID',
              requirement: FieldRequirement.required,
              hint: 'Enter email ID',
              errorText: _errors['email_id'],
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              isReadOnly: _initial.isEdit,
            ),
            if (!isOwner) ...[
              gap,
              TeamAccessOptions(
                options: widget.data.accessTypes,
                selected: _access,
                errorText: _errors['access_type'],
                onChanged: widget.viewer.isRecruiter
                    ? null
                    : (option) => setState(() => _access = option.apiValue),
              ),
            ],
            const SizedBox(height: AppSpacing.xs),
          ],
        ),
      ),
    );
  }
}
