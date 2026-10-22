import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:second_careers/stylesheet/app_text.dart';

void main() {
  const scale = <String, (double, FontWeight)>{
    'hero': (26, FontWeight.w800),
    'displaySmall': (24, FontWeight.w800),
    'titleLarge': (20, FontWeight.w800),
    'titleMedium': (16, FontWeight.w700),
    'titleSmall': (15, FontWeight.w700),
    'bodyLarge': (14, FontWeight.w500),
    'bodyMedium': (13, FontWeight.w400),
    'labelLarge': (12, FontWeight.w700),
    'bodySmall': (12, FontWeight.w600),
    'eyebrow': (11, FontWeight.w800),
    'button': (14, FontWeight.w700),
  };
  final tokens = <String, TextStyle>{
    'hero': AppText.hero,
    'displaySmall': AppText.displaySmall,
    'titleLarge': AppText.titleLarge,
    'titleMedium': AppText.titleMedium,
    'titleSmall': AppText.titleSmall,
    'bodyLarge': AppText.bodyLarge,
    'bodyMedium': AppText.bodyMedium,
    'labelLarge': AppText.labelLarge,
    'bodySmall': AppText.bodySmall,
    'eyebrow': AppText.eyebrow,
    'button': AppText.button,
  };

  test('AppText tokens match the type scale table', () {
    scale.forEach((name, spec) {
      expect(tokens[name]!.fontSize, spec.$1, reason: '$name size');
      expect(tokens[name]!.fontWeight, spec.$2, reason: '$name weight');
    });
  });

  test('no token below 10px, reading text at least 13px', () {
    for (final t in tokens.values) {
      expect(t.fontSize! >= 10, isTrue);
    }
    expect(AppText.bodyMedium.fontSize! >= 13, isTrue);
    expect(AppText.bodyLarge.fontSize! >= 13, isTrue);
  });

  test('titles stay larger than the text under them', () {
    expect(AppText.titleMedium.fontSize! > AppText.bodyLarge.fontSize!, isTrue);
    expect(AppText.titleSmall.fontSize! > AppText.bodyMedium.fontSize!, isTrue);
  });
}
