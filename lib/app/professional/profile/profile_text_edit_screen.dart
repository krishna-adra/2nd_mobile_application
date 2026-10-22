import 'package:flutter/material.dart';

import '../../../components/common/buttons/accent_button.dart';
import '../../../components/professional/profile/page_header.dart';
import '../../../components/professional/profile/profile_text_field.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../utils/toast.dart';
import '../../../validate/common/validators.dart';
import '../../../components/common/fields/field_requirement.dart';

const int _kMaxTextLength = 900;
const int _kVisibleLines = 8;

/// One big text box with a Save button, shared by About and Preferences.
/// [validate] returns the web's errors keyed by [errorKey]; [save] resolves to
/// an error message or null.
class ProfileTextEditScreen extends StatefulWidget {
  const ProfileTextEditScreen({
    super.key,
    required this.title,
    required this.label,
    required this.hint,
    this.requirement = FieldRequirement.none,
    required this.initial,
    required this.errorKey,
    required this.validate,
    required this.save,
  });

  final String title;
  final String label;
  final String hint;

  /// Required `*` / optional marker after the label.
  final FieldRequirement requirement;
  final String initial;
  final String errorKey;
  final FormErrors Function(String text) validate;
  final Future<String?> Function(String text) save;

  @override
  State<ProfileTextEditScreen> createState() => _ProfileTextEditScreenState();
}

class _ProfileTextEditScreenState extends State<ProfileTextEditScreen> {
  late final _controller = TextEditingController(text: widget.initial);
  FormErrors _errors = const {};
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final errors = widget.validate(_controller.text);
    setState(() => _errors = errors);
    if (errors.isNotEmpty) return;
    setState(() => _saving = true);
    final error = await widget.save(_controller.text.trim());
    if (!mounted) return;
    setState(() => _saving = false);
    if (error == null) {
      Navigator.pop(context);
    } else {
      showToast(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          PageHeader(title: widget.title),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.gutter),
              children: [
                ProfileTextField(
                  controller: _controller,
                  label: widget.label,
                  requirement: widget.requirement,
                  hint: widget.hint,
                  maxLines: _kVisibleLines,
                  maxLength: _kMaxTextLength,
                  keyboardType: TextInputType.multiline,
                  textInputAction: TextInputAction.newline,
                  textCapitalization: TextCapitalization.sentences,
                  errorText: _errors[widget.errorKey],
                ),
                const SizedBox(height: AppSpacing.lg),
                AccentButton(
                  label: 'Save',
                  icon: AppIcons.check,
                  isLoading: _saving,
                  onPressed: _save,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
