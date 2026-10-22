import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/components/common/fields/app_text_field.dart';
import 'package:second_careers/components/common/fields/field_label.dart';
import 'package:second_careers/components/common/fields/field_requirement.dart';
import 'package:second_careers/stylesheet/app_colors.dart';
import 'package:second_careers/stylesheet/app_theme.dart';

Widget _host(Widget child) => MaterialApp(
  theme: AppTheme.light,
  home: Scaffold(
    body: Padding(padding: const EdgeInsets.all(16), child: child),
  ),
);

/// The marker spans after the label text of the first rich [Text].
List<InlineSpan> _children(WidgetTester tester) {
  final text = tester.widget<Text>(
    find
        .descendant(of: find.byType(FieldLabel), matching: find.byType(Text))
        .first,
  );
  return (text.textSpan! as TextSpan).children ?? const [];
}

void main() {
  group('FieldLabel', () {
    testWidgets('required adds a red asterisk and "required" semantics', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const FieldLabel(
            label: 'Email',
            requirement: FieldRequirement.required,
          ),
        ),
      );
      final marker = _children(tester).single as TextSpan;
      expect(marker.text, ' *');
      expect(marker.style!.color, AppColors.error);
      expect(find.bySemanticsLabel('Email, required'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('optional adds a muted "(optional)" and "optional" semantics', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const FieldLabel(
            label: 'Gender',
            requirement: FieldRequirement.optional,
          ),
        ),
      );
      final marker = _children(tester).single as TextSpan;
      expect(marker.text, ' (optional)');
      expect(marker.style!.color, AppColors.subtle);
      expect(find.bySemanticsLabel('Gender, optional'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('none draws the plain label', (tester) async {
      await pumpNone(tester);
      expect(_children(tester), isEmpty);
      expect(find.text('City'), findsOneWidget);
    });

    test('semanticsFor and FieldRequirement.of', () {
      expect(FieldLabel.semanticsFor('A', FieldRequirement.none), 'A');
      expect(FieldRequirement.of(isRequired: true), FieldRequirement.required);
      expect(FieldRequirement.of(isRequired: false), FieldRequirement.optional);
    });

    testWidgets('AppTextField forwards the requirement to its label', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          AppTextField(
            controller: TextEditingController(),
            label: 'Phone',
            hint: 'Phone',
            requirement: FieldRequirement.required,
          ),
        ),
      );
      expect(find.text('Phone *'), findsOneWidget);
    });
  });
}

Future<void> pumpNone(WidgetTester tester) =>
    tester.pumpWidget(_host(const FieldLabel(label: 'City')));
