import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/professional/profile_entries.dart';
import '../../../store/professional/profile_store.dart';
import '../../../utils/toast.dart';
import '../../../validate/professional/profile_validators.dart';
import '../../../validate/common/validators.dart';
import 'profile_sheet.dart';
import 'profile_text_field.dart';
import 'sheet_footer.dart';
import '../../common/fields/field_requirement.dart';

const int _kMaxDescription = 900;

/// Add or edit one additional-info note (web `professional_profile_additional_info_edit`).
class AdditionalInfoSheet extends StatefulWidget {
  const AdditionalInfoSheet({super.key, this.info});

  final AdditionalInfo? info;

  @override
  State<AdditionalInfoSheet> createState() => _AdditionalInfoSheetState();
}

class _AdditionalInfoSheetState extends State<AdditionalInfoSheet> {
  late final _title = TextEditingController(text: widget.info?.title);
  late final _description = TextEditingController(
    text: widget.info?.description,
  );
  FormErrors _errors = const {};
  bool _busy = false;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final errors = validateAdditionalInfo(title: _title.text);
    setState(() => _errors = errors);
    if (errors.isNotEmpty) return;
    setState(() => _busy = true);
    final info = widget.info;
    final error = await context.read<ProfileStore>().saveAdditionalInfo({
      'title': _title.text.trim(),
      'description': _description.text.trim(),
      if (info != null) ...{'id': info.id, 'info_id': info.id},
    });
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
    return ProfileSheet(
      title: widget.info == null ? 'Add information' : 'Edit information',
      footer: SheetFooter(
        primaryLabel: 'Save',
        onPrimary: _save,
        isBusy: _busy,
      ),
      children: [
        ProfileTextField(
          controller: _title,
          label: 'Title',
          requirement: FieldRequirement.required,
          hint: 'Enter your title',
          errorText: _errors['title'],
          textCapitalization: TextCapitalization.sentences,
        ),
        ProfileTextField(
          controller: _description,
          label: 'Description',
          requirement: FieldRequirement.optional,
          hint: 'Add details',
          maxLines: 6,
          maxLength: _kMaxDescription,
          keyboardType: TextInputType.multiline,
          textInputAction: TextInputAction.newline,
          textCapitalization: TextCapitalization.sentences,
        ),
      ],
    );
  }
}
