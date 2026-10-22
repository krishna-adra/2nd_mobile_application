import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/components/common/fields/select_field.dart';
import 'package:second_careers/components/employer/post_job/post_choice_group.dart';
import 'package:second_careers/components/employer/post_job/post_text_area.dart';
import 'package:second_careers/components/professional/profile/month_field.dart';
import 'package:second_careers/components/professional/profile/profile_text_field.dart';
import 'package:second_careers/components/common/fields/field_requirement.dart';
import 'package:second_careers/stylesheet/app_theme.dart';

Widget _host(Widget child) => MaterialApp(
  theme: AppTheme.light,
  home: Scaffold(body: child),
);

/// Rendered label text (label plus marker) per field, from the web validators.
const _expected = <String, String>{
  'Job role': 'Job role *',
  'Candidate experience': 'Candidate experience (optional)',
  'Schedule': 'Schedule (optional)',
  'Workplace type': 'Workplace type *',
};

void main() {
  group('post job basics markers (web employer_create_job.js)', () {
    for (final entry in _expected.entries) {
      testWidgets(entry.key, (tester) async {
        final plain = entry.value;
        final requirement = plain.endsWith('*')
            ? FieldRequirement.required
            : FieldRequirement.optional;
        await tester.pumpWidget(
          _host(
            PostChoiceGroup(
              label: entry.key,
              requirement: requirement,
              options: const ['A'],
              value: '',
              onChanged: (_) {},
            ),
          ),
        );
        expect(find.text(plain), findsOneWidget);
      });
    }
  });

  final controller = TextEditingController();
  final widgets = <String, (Widget, String)>{
    'post job overview': (
      PostTextArea(
        controller: controller,
        label: 'Job overview',
        hint: 'h',
        requirement: FieldRequirement.required,
        onChanged: (_) {},
      ),
      'Job overview *',
    ),
    'post job about company': (
      PostTextArea(
        controller: controller,
        label: 'About your organisation',
        hint: 'h',
        requirement: FieldRequirement.optional,
        onChanged: (_) {},
      ),
      'About your organisation (optional)',
    ),
    'signup gender': (
      SelectField(
        label: 'Gender',
        options: const [],
        value: null,
        onChanged: (_) {},
        requirement: FieldRequirement.optional,
      ),
      'Gender (optional)',
    ),
    'experience description': (
      ProfileTextField(
        controller: controller,
        label: 'Description',
        requirement: FieldRequirement.optional,
      ),
      'Description (optional)',
    ),
    'experience start': (
      MonthField(
        label: 'Start',
        value: '',
        onChanged: (_) {},
        requirement: FieldRequirement.required,
      ),
      'Start *',
    ),
    'filter box (no marker)': (
      ProfileTextField(controller: controller, label: 'Search', hint: 'Type'),
      'Search',
    ),
  };
  group('shared label widgets render the marker', () {
    widgets.forEach((name, spec) {
      testWidgets(name, (tester) async {
        await tester.pumpWidget(_host(SingleChildScrollView(child: spec.$1)));
        expect(find.text(spec.$2), findsOneWidget);
      });
    });
  });
}
