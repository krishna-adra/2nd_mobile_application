import 'package:flutter/material.dart';

import '../../../models/professional/profile_entries.dart';
import '../../../utils/toast.dart';
import '../../../validate/common/validators.dart';
import 'profile_select_field.dart';
import 'profile_sheet.dart';
import 'sheet_footer.dart';
import '../../common/fields/field_requirement.dart';

/// Texts and rules that make [LevelEntrySheet] a skill or a language form.
class LevelEntrySpec {
  const LevelEntrySpec({
    required this.noun,
    required this.nameLabel,
    required this.levelLabel,
    required this.names,
    required this.levels,
    required this.nameIcon,
    required this.nameErrorKey,
    required this.levelErrorKey,
    required this.validate,
  });

  /// "skill" / "language", used in the sheet title.
  final String noun;
  final String nameLabel;
  final String levelLabel;
  final List<String> names;
  final List<String> levels;
  final IconData nameIcon;
  final String nameErrorKey;
  final String levelErrorKey;
  final FormErrors Function({required String? name, required String? level})
  validate;
}

/// Add or edit one skill or language: a name and a level. The name is locked
/// when editing, as on the web.
class LevelEntrySheet extends StatefulWidget {
  const LevelEntrySheet({
    super.key,
    required this.spec,
    required this.save,
    this.entry,
  });

  final LevelEntrySpec spec;
  final LevelEntry? entry;

  /// Stores the entry; resolves to an error message or null.
  final Future<String?> Function(
    String name,
    String level,
    LevelEntry? existing,
  )
  save;

  @override
  State<LevelEntrySheet> createState() => _LevelEntrySheetState();
}

class _LevelEntrySheetState extends State<LevelEntrySheet> {
  late String? _name = widget.entry?.name;
  late String? _level = widget.entry?.level.isEmpty == true
      ? null
      : widget.entry?.level;
  FormErrors _errors = const {};
  bool _busy = false;

  Future<void> _save() async {
    final errors = widget.spec.validate(name: _name, level: _level);
    setState(() => _errors = errors);
    if (errors.isNotEmpty) return;
    setState(() => _busy = true);
    final error = await widget.save(_name!, _level!, widget.entry);
    if (!mounted) return;
    setState(() => _busy = false);
    if (error == null) {
      Navigator.pop(context);
    } else {
      showToast(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final spec = widget.spec;
    final isEdit = widget.entry != null;
    return ProfileSheet(
      title: '${isEdit ? 'Edit' : 'Add'} ${spec.noun}',
      footer: SheetFooter(
        primaryLabel: isEdit ? 'Update' : 'Add',
        onPrimary: _save,
        isBusy: _busy,
      ),
      children: [
        ProfileSelectField(
          label: spec.nameLabel,
          requirement: FieldRequirement.required,
          options: spec.names,
          value: _name,
          isEnabled: !isEdit,
          errorText: _errors[spec.nameErrorKey],
          onChanged: (v) => setState(() => _name = v),
        ),
        ProfileSelectField(
          label: spec.levelLabel,
          requirement: FieldRequirement.required,
          options: spec.levels,
          value: _level,
          isEnabled: _name != null,
          errorText: _errors[spec.levelErrorKey],
          onChanged: (v) => setState(() => _level = v),
        ),
      ],
    );
  }
}
