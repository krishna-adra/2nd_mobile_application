import 'package:flutter/material.dart';

import '../../common/fields/field_requirement.dart';
import '../../../json/common/auth_json.dart';
import '../../../json/employer/post_job_json.dart';
import '../../../models/employer/job_form.dart';
import '../../../store/employer/post_job_store.dart';
import '../../common/cards/surface_card.dart';
import '../../common/fields/app_text_field.dart';
import '../../common/fields/select_field.dart';
import 'editor/job_description_editor.dart';
import 'post_skills_field.dart';

const double _kCardPadding = 20;
const double _kFieldGap = 18;

/// Step 3 of the wizard: skills, functional specialisation and the job
/// description (board App-Emp-PostStep3).
class PostSkillsForm extends StatefulWidget {
  const PostSkillsForm({super.key, required this.store});

  final PostJobStore store;

  @override
  State<PostSkillsForm> createState() => _PostSkillsFormState();
}

class _PostSkillsFormState extends State<PostSkillsForm> {
  late final TextEditingController _others = TextEditingController(
    text: widget.store.form.specialisationOthers,
  );

  @override
  void dispose() {
    _others.dispose();
    super.dispose();
  }

  void _handleSpecialisation(Option? option) {
    final label = option?.label ?? '';
    if (label != kOthersLabel) _others.clear();
    widget.store.edit((f) {
      f.specialisation = label;
      if (label != kOthersLabel) f.specialisationOthers = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final json = store.json!;
    final form = store.form;
    final errors = store.errors;
    final specialisations = PostJobJson.asOptions(json.specialisations);
    const gap = SizedBox(height: _kFieldGap);
    return SurfaceCard(
      padding: const EdgeInsets.all(_kCardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PostSkillsField(
            options: json.skills,
            selected: form.skills,
            errorText: errors['skills'],
            onChanged: (v) => store.edit((f) => f.skills = v),
          ),
          gap,
          SelectField(
            label: 'Functional specialization',
            requirement: FieldRequirement.required,
            options: specialisations,
            value: PostJobJson.optionFor(specialisations, form.specialisation),
            errorText: form.specialisation == kOthersLabel
                ? null
                : errors['specialisation'],
            onChanged: _handleSpecialisation,
          ),
          if (form.specialisation == kOthersLabel) ...[
            gap,
            AppTextField(
              controller: _others,
              label: 'Other specialisation',
              requirement: FieldRequirement.required,
              hint: 'Enter a specialisation',
              errorText: errors['specialisation'],
              onChanged: (v) => store.edit((f) => f.specialisationOthers = v),
            ),
          ],
          gap,
          JobDescriptionEditor(
            initialHtml: form.jobDesc,
            errorText: errors['job_desc'],
            onChanged: (html) => store.edit((f) => f.jobDesc = html),
          ),
        ],
      ),
    );
  }
}
