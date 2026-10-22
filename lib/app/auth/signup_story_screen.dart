import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../components/common/buttons/accent_button.dart';
import '../../components/auth/resume_upload_box.dart';
import '../../components/common/fields/multi_select_field.dart';
import '../../components/common/fields/app_text_field.dart';
import '../../components/common/layout/auth_scaffold.dart';
import '../../components/common/layout/screen_heading.dart';
import '../../components/auth/step_progress_bar.dart';
import '../../json/common/auth_json.dart';
import '../../models/common/picked_document.dart';
import '../../store/common/signup_store.dart';
import '../../stylesheet/app_colors.dart';
import '../../stylesheet/app_spacing.dart';
import '../../stylesheet/app_text.dart';
import '../../utils/toast.dart';
import '../../validate/common/file_rules.dart';
import '../../validate/common/validators.dart';
import '../common/app_routes.dart';
import '../../utils/input_formatters.dart';
import '../../components/common/fields/field_label.dart';
import '../../components/common/fields/field_requirement.dart';

const int _kMaxYearsDigits = 3;
const double _kFieldGap = 14;
const double _kHeadingGap = 20;

/// Signup step 3: experience, industries, sectors and functions (web "Your Career Story").
class SignupStoryScreen extends StatefulWidget {
  const SignupStoryScreen({super.key, required this.data});

  final AuthJson data;

  @override
  State<SignupStoryScreen> createState() => _SignupStoryScreenState();
}

class _SignupStoryScreenState extends State<SignupStoryScreen> {
  final _years = TextEditingController();
  List<Option> _industries = const [];
  List<Option> _sectors = const [];
  List<Option> _functions = const [];
  PickedDocument? _resume;
  FormErrors _errors = const {};

  @override
  void dispose() {
    _years.dispose();
    super.dispose();
  }

  List<String> _labels(List<Option> options) => [
    for (final o in options) o.label,
  ];

  Future<void> _submit() async {
    final errors = validateCareerStory(
      yearsOfExperience: _years.text,
      industries: _labels(_industries),
      sectors: _labels(_sectors),
      functions: _labels(_functions),
    );
    setState(() => _errors = errors);
    if (errors.isNotEmpty) return;

    final store = context.read<SignupStore>();
    final ok = await store.submitCareerStory({
      'years_of_experience': _years.text.trim(),
      'industry_sector': _labels(_industries).join(','),
      'sector': _labels(_sectors).join(','),
      'functional_specification': _labels(_functions).join(','),
    }, resume: _resume);
    if (!mounted) return;
    if (ok) {
      await Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.signupSuccess,
        (_) => false,
      );
    } else {
      showToast(
        context,
        store.error ?? 'Something went wrong. Please try again.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.select<SignupStore, bool>((s) => s.isBusy);
    return AuthScaffold(
      topSpacing: AppSpacing.lg,
      trailing: const StepProgressBar(step: 3),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ScreenHeading(
            title: 'Your career\nstory',
            subtitle:
                'Add your industries and resume. You can edit this later.',
          ),
          const SizedBox(height: _kHeadingGap),
          AppTextField(
            controller: _years,
            label: 'Years of experience',
            requirement: FieldRequirement.required,
            hint: 'Enter in years',
            keyboardType: TextInputType.number,
            inputFormatters: const [
              DigitsOnlyFormatter(maxLength: _kMaxYearsDigits),
            ],
            errorText: _errors['years_of_experience'],
          ),
          const SizedBox(height: _kFieldGap),
          MultiSelectField(
            label: 'Industries',
            requirement: FieldRequirement.required,
            options: widget.data.industries,
            selected: _industries,
            onChanged: (v) => setState(() => _industries = v),
            errorText: _errors['industry_sector'],
          ),
          const SizedBox(height: _kFieldGap),
          MultiSelectField(
            label: 'Sectors',
            requirement: FieldRequirement.required,
            options: widget.data.sectors,
            selected: _sectors,
            onChanged: (v) => setState(() => _sectors = v),
            errorText: _errors['sector'],
          ),
          const SizedBox(height: _kFieldGap),
          MultiSelectField(
            label: 'Functional roles',
            requirement: FieldRequirement.required,
            options: widget.data.functionalSpecializations,
            selected: _functions,
            onChanged: (v) => setState(() => _functions = v),
            errorText: _errors['functional_specification'],
          ),
          const SizedBox(height: _kFieldGap),
          FieldLabel(
            label: 'Resume',
            requirement: FieldRequirement.optional,
            style: AppText.labelLarge.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.heading,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          ResumeUploadBox(
            rule: FileRules.signupResume,
            file: _resume,
            onChanged: (file) => setState(() => _resume = file),
          ),
        ],
      ),
      bottom: AccentButton(
        label: 'Finish',
        onPressed: _submit,
        isLoading: busy,
      ),
    );
  }
}
