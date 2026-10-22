import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../components/employer/common/employer_footer_buttons.dart';
import '../../../components/employer/common/employer_form_scaffold.dart';
import '../../../components/common/fields/field_frame.dart';
import '../../../public/app_icons.dart';
import '../../../store/employer/employer_profile_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../utils/toast.dart';
import '../../../validate/employer/employer_profile_validators.dart';
import '../../../components/common/fields/bare_input_decoration.dart';
import '../../../components/common/fields/field_requirement.dart';

/// Most characters the web allows in the organisation description.
const int kMaxOrgDescription = 2000;
const int _kVisibleLines = 10;

/// "About the organisation" edit page (board App-Emp-EditAbout): one big text
/// box, saved to `/update_org_description`.
class EmployerEditAboutScreen extends StatefulWidget {
  const EmployerEditAboutScreen({super.key});

  @override
  State<EmployerEditAboutScreen> createState() =>
      _EmployerEditAboutScreenState();
}

class _EmployerEditAboutScreenState extends State<EmployerEditAboutScreen> {
  late final _controller = TextEditingController(
    text: context.read<EmployerProfileStore>().profile?.description ?? '',
  );
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final errors = validateOrganisationDescription(_controller.text);
    setState(() => _error = errors['org_desc']);
    if (errors.isNotEmpty) return;
    setState(() => _saving = true);
    final error = await context.read<EmployerProfileStore>().saveDescription(
      _controller.text.trim(),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (error != null) {
      showToast(context, error);
      return;
    }
    showToast(context, 'Description updated');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return EmployerFormScaffold(
      title: 'About the organisation',
      footer: EmployerFooterButtons(
        primaryLabel: _saving ? 'Saving...' : 'Save',
        isLoading: _saving,
        onPrimary: _save,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.gutter,
          AppSpacing.md,
          AppSpacing.gutter,
          AppSpacing.lg,
        ),
        children: [
          FieldFrame(
            label: 'Organisation description',
            requirement: FieldRequirement.required,
            errorText: _error,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: TextField(
                controller: _controller,
                minLines: _kVisibleLines,
                maxLines: _kVisibleLines,
                keyboardType: TextInputType.multiline,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(kMaxOrgDescription),
                ],
                style: AppText.bodyLarge.copyWith(color: AppColors.heading),
                decoration: bareInputDecoration(
                  hintText: 'Write something about your organisation...',
                  hintStyle: AppText.bodyLarge.copyWith(color: AppColors.faint),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Tell professionals what you do, how big you are and what it is like to work with you. (Max $kMaxOrgDescription characters)',
            style: AppText.bodySmall.copyWith(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              const Icon(
                AppIcons.visibilityOutline,
                size: 18,
                color: AppColors.muted,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Shown on your job posts and your organisation profile.',
                  style: AppText.bodySmall.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
