import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../json/common/auth_json.dart';
import '../../../json/employer/post_job_json.dart';
import '../../../models/employer/job_form.dart';
import '../../../store/employer/post_job_store.dart';
import '../../../validate/employer/create_job_validator.dart';
import '../../common/cards/surface_card.dart';
import '../../common/fields/app_text_field.dart';
import '../../common/fields/field_requirement.dart';
import '../../common/fields/select_field.dart';
import 'post_about_company_box.dart';
import 'post_choice_group.dart';
import 'post_duration_row.dart';
import 'post_location_picker.dart';
import 'post_pay_section.dart';
import 'post_text_area.dart';

const double _kCardPadding = 20;
const double _kFieldGap = 18;

/// Step 2 of the wizard: everything about the role (board App-Emp-PostStep2).
/// Text controllers live here; every change goes straight to [store].
class PostBasicsForm extends StatefulWidget {
  const PostBasicsForm({super.key, required this.store});

  final PostJobStore store;

  @override
  State<PostBasicsForm> createState() => _PostBasicsFormState();
}

class _PostBasicsFormState extends State<PostBasicsForm> {
  late final JobForm _initial = widget.store.form;
  late final TextEditingController _about = TextEditingController(
    text: _initial.aboutCompany,
  );
  late final TextEditingController _title = TextEditingController(
    text: _initial.jobTitle,
  );
  late final TextEditingController _overview = TextEditingController(
    text: _initial.jobOverview,
  );
  late final TextEditingController _duration = TextEditingController(
    text: _initial.durationValue,
  );
  late final TextEditingController _amount = TextEditingController(
    text: _initial.annualCompensation,
  );

  @override
  void dispose() {
    for (final c in [_about, _title, _overview, _duration, _amount]) {
      c.dispose();
    }
    super.dispose();
  }

  void _handleJobType(String value) {
    final permanent = RegExp('permanent', caseSensitive: false).hasMatch(value);
    if (permanent) _duration.text = kDefaultDuration;
    widget.store.edit((f) {
      f.jobType = value;
      if (permanent) {
        f.durationValue = kDefaultDuration;
        f.durationUnit = '';
      }
    });
  }

  void _handleWorkplace(String value) => widget.store.edit((f) {
    f.workplaceType = value;
    if (value == kRemoteLabel) f.locations = [];
  });

  void _handlePaid(String value) {
    if (value != kPaidLabel) _amount.clear();
    widget.store.edit((f) {
      f.isPaid = value;
      f.currency = '';
      if (value != kPaidLabel) f.annualCompensation = '';
    });
  }

  void _addLocation(String city) => widget.store.edit((f) {
    if (!f.locations.contains(city)) f.locations = [...f.locations, city];
  });

  Widget _select(
    String label,
    List<String> values,
    String current,
    ValueChanged<String> set,
    String? error,
    FieldRequirement requirement,
  ) {
    final options = PostJobJson.asOptions(values);
    return SelectField(
      label: label,
      requirement: requirement,
      options: options,
      value: PostJobJson.optionFor(options, current),
      errorText: error,
      onChanged: (Option? o) => set(o?.label ?? ''),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final json = store.json!;
    final f = store.form;
    final e = store.errors;
    const gap = SizedBox(height: _kFieldGap);
    return SurfaceCard(
      padding: const EdgeInsets.all(_kCardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (store.showAboutCompany) ...[
            PostAboutCompanyBox(
              controller: _about,
              errorText: e['about_company'],
              onChanged: (v) => store.edit((f) => f.aboutCompany = v),
            ),
            gap,
          ],
          AppTextField(
            controller: _title,
            label: 'Job role',
            requirement: FieldRequirement.required,
            hint: 'Enter your job role here',
            errorText: e['job_title'],
            inputFormatters: [
              LengthLimitingTextInputFormatter(kJobTitleMaxLength),
            ],
            onChanged: (v) => store.edit((f) => f.jobTitle = v),
          ),
          gap,
          PostTextArea(
            controller: _overview,
            label: 'Job overview',
            requirement: FieldRequirement.required,
            limitNote: 'Max $kOverviewMaxLength characters',
            hint: 'Enter an overview of the job',
            maxLength: kOverviewMaxLength,
            minLines: 5,
            errorText: e['job_overview'],
            onChanged: (v) => store.edit((f) => f.jobOverview = v),
          ),
          gap,
          PostChoiceGroup(
            label: 'Workplace type',
            requirement: FieldRequirement.required,
            options: json.workplaceTypes,
            value: f.workplaceType,
            errorText: e['workplace_type'],
            onChanged: _handleWorkplace,
          ),
          gap,
          PostChoiceGroup(
            label: 'Time commitment',
            requirement: FieldRequirement.required,
            options: json.timeCommitments,
            value: f.timeCommitment,
            errorText: e['time_commitment'],
            onChanged: (v) => store.edit((f) => f.timeCommitment = v),
          ),
          if (!f.isRemote) ...[
            gap,
            PostLocationPicker(
              locations: f.locations,
              errorText: e['location'],
              onAdd: _addLocation,
              onRemove: (c) =>
                  store.edit((f) => f.locations = [...f.locations]..remove(c)),
            ),
          ],
          gap,
          _select(
            'Time zone',
            json.timeZones,
            f.timeZone,
            (v) => store.edit((f) => f.timeZone = v),
            e['time_zone'],
            FieldRequirement.required,
          ),
          gap,
          PostChoiceGroup(
            label: 'Job type',
            requirement: FieldRequirement.required,
            options: json.jobTypes,
            value: f.jobType,
            errorText: e['job_type'],
            onChanged: _handleJobType,
          ),
          if (!f.isPermanent) ...[
            gap,
            PostDurationRow(
              controller: _duration,
              unitOptions: json.durations,
              unit: f.durationUnit,
              errorText: e['duration'] ?? e['duration_value'],
              onValueChanged: (v) => store.edit((f) => f.durationValue = v),
              onUnitChanged: (v) => store.edit((f) => f.durationUnit = v),
            ),
          ],
          gap,
          PostChoiceGroup(
            label: 'Candidate experience',
            requirement: FieldRequirement.optional,
            isClearable: true,
            options: json.candidateExperiences,
            value: f.candidateExperience,
            onChanged: (v) => store.edit((f) => f.candidateExperience = v),
          ),
          gap,
          PostPaySection(
            compensations: json.compensations,
            currencies: json.currencies,
            isPaid: f.isPaid,
            currency: f.currency,
            amountController: _amount,
            paidError: e['is_paid'],
            amountError: e['annual_compensation'],
            onPaidChanged: _handlePaid,
            onCurrencyChanged: (v) => store.edit((f) => f.currency = v),
            onAmountChanged: (v) => store.edit((f) => f.annualCompensation = v),
          ),
          gap,
          PostChoiceGroup(
            label: 'Schedule',
            requirement: FieldRequirement.optional,
            isClearable: true,
            options: json.schedules,
            value: f.workSchedule,
            onChanged: (v) => store.edit((f) => f.workSchedule = v),
          ),
        ],
      ),
    );
  }
}
