import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/components/professional/agents/resume/diff_text.dart';
import 'package:second_careers/models/professional/resume_builder/resume_compare.dart';

String _kinds(List<DiffPart> parts, DiffKind kind) =>
    parts.where((p) => p.kind == kind).map((p) => p.text).join('|');

void main() {
  group('diffWords', () {
    test('identical text has no added or removed words', () {
      final parts = diffWords('Led a team of five', 'Led a team of five');
      expect(parts.every((p) => p.kind == DiffKind.same), isTrue);
      expect(parts.map((p) => p.text).join(), 'Led a team of five');
    });

    test('marks only the words that differ', () {
      final parts = diffWords('Managed a small team', 'Managed a large team');
      expect(_kinds(parts, DiffKind.added), 'large');
      expect(_kinds(parts, DiffKind.removed), 'small');
    });

    test('an addition at the end is added, nothing removed', () {
      final parts = diffWords('Led teams', 'Led teams across India');
      expect(_kinds(parts, DiffKind.added), 'across|India');
      expect(_kinds(parts, DiffKind.removed), '');
    });

    test('words dropped at the end are removed', () {
      final parts = diffWords('Led teams across India', 'Led teams');
      expect(_kinds(parts, DiffKind.removed), 'across|India');
      expect(parts.last.kind, DiffKind.removed);
    });

    test('empty original makes every word added', () {
      final parts = diffWords('', 'brand new');
      expect(_kinds(parts, DiffKind.added), 'brand|new');
    });
  });

  group('groupDiffParts', () {
    test('joins neighbouring added words into one run', () {
      final groups = groupDiffParts(diffWords('Led teams', 'Led large global teams'));
      final added = groups.where((g) => g.kind == DiffKind.added).toList();
      expect(added, hasLength(1));
      expect(added.single.text, 'large global');
    });

    test('joins same-kind words split by a space', () {
      final groups = groupDiffParts(diffWords('a old words z', 'a new text z'));
      expect(groups.where((g) => g.kind == DiffKind.removed).single.text, 'old words');
      expect(groups.where((g) => g.kind == DiffKind.added).single.text, 'new text');
    });
  });

  group('DiffText', () {
    testWidgets('no original shows plain text', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: DiffText(text: 'Hello world')),
      );
      expect(find.text('Hello world'), findsOneWidget);
    });

    testWidgets('same as the original shows plain text', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: DiffText(text: 'Hello world', original: 'Hello world')),
      );
      expect(find.text('Hello world'), findsOneWidget);
    });

    testWidgets('removed words use lineThrough, added words are highlighted', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: DiffText(text: 'big team', original: 'small team')),
      );
      final rich = tester.widget<RichText>(find.byType(RichText).last);
      final spans = <TextSpan>[];
      rich.text.visitChildren((s) {
        if (s is TextSpan && s.text != null) spans.add(s);
        return true;
      });
      final removed = spans.firstWhere((s) => s.text == 'small');
      final added = spans.firstWhere((s) => s.text == 'big');
      expect(removed.style?.decoration, TextDecoration.lineThrough);
      expect(added.style?.backgroundColor, isNotNull);
      expect(added.style?.decoration, isNot(TextDecoration.lineThrough));
    });
  });

  group('profile changes', () {
    Map<String, dynamic> profile({String about = 'Hi', String title = 'Manager'}) => {
      'about': {'text': about},
      'preferences': '',
      'skills': [
        {'skill_name': 'Excel'},
      ],
      'experience': [
        {
          'id': 1,
          'job_title': title,
          'company_name': 'Acme',
          'start_date': '2020-01',
          'end_date': 'Present',
          'job_description': 'Ran ops',
        },
      ],
      'education': <Map<String, dynamic>>[],
      'languages': [
        {'id': 2, 'language': 'English', 'level': 'Fluent'},
      ],
      'social_links': <Map<String, dynamic>>[],
    };

    test('identical profiles have no changes', () {
      expect(profileChangesFromOriginal(profile(), profile()), isEmpty);
    });

    test('reports the changed section and entry', () {
      final keys = profileChangesFromOriginal(profile(), profile(about: 'Hello', title: 'Director'));
      expect(keys, containsAll(['about', 'experience:1']));
      expect(keys, isNot(contains('languages:2')));
    });

    test('a new skill marks the skill section', () {
      final after = profile()..['skills'] = [
        {'skill_name': 'Excel'},
        {'skill_name': 'SQL'},
      ];
      expect(profileChangesFromOriginal(profile(), after), contains('skill'));
    });

    test('isSectionChanged sees removed items', () {
      final after = profile()..['languages'] = <Map<String, dynamic>>[];
      final keys = profileChangesFromOriginal(profile(), after);
      expect(isSectionChanged('languages', keys, profile(), after), isTrue);
    });

    test('original profile comes from the dashboard shape', () {
      final p = originalProfileFromDashboard({
        'about': 'x',
        'experience': [
          {'id': 1, 'job_title': 'A', 'start_date': 'Jan 2020', 'end_date': ''},
        ],
        'languages': [
          {'id': 3, 'language_known': 'Hindi', 'language_level': 'Native'},
        ],
      });
      expect((p['about'] as Map)['text'], 'x');
      expect((p['experience'] as List).first['start_date'], '2020-01');
      expect((p['languages'] as List).first['language'], 'Hindi');
    });
  });

  group('dates', () {
    test('formatMonth', () {
      expect(formatMonth('2023-06'), 'Jun 2023');
      expect(formatMonth('Present'), 'Present');
      expect(formatRange('2020-01', 'Present'), 'Jan 2020 – Present');
    });

    test('monthValue', () {
      expect(monthValue('Jan 2020'), '2020-01');
      expect(monthValue('2020'), '2020');
      expect(monthValue('Ongoing'), 'Present');
      expect(monthValue('', '2019'), ''); // as the web: no digits, returned as it is
    });
  });
}
