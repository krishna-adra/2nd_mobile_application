import 'package:flutter/material.dart';

import '../../public/app_icons.dart';
import '../../stylesheet/app_colors.dart';
import '../../stylesheet/app_radius.dart';
import '../../stylesheet/app_spacing.dart';
import '../../stylesheet/app_text.dart';

const int _kMinLength = 8;

typedef _Rule = ({String label, bool Function(String) test});

final List<_Rule> _rules = [
  (
    label: 'At least $_kMinLength characters',
    test: (p) => p.length >= _kMinLength,
  ),
  (
    label: 'Upper and lower case letters',
    test: (p) => RegExp('[A-Z]').hasMatch(p) && RegExp('[a-z]').hasMatch(p),
  ),
  (label: 'One number', test: (p) => RegExp('[0-9]').hasMatch(p)),
  (
    label: 'One symbol like ! or #',
    test: (p) => RegExp(r'[^\w\s]').hasMatch(p),
  ),
];

/// Live checklist and 4-segment meter for the password rules the web enforces.
class PasswordStrengthCard extends StatelessWidget {
  const PasswordStrengthCard({super.key, required this.password});

  final String password;

  String _verdict(int passed) => switch (passed) {
    4 => 'Strong',
    3 => 'Good',
    2 => 'Fair',
    _ => 'Weak',
  };

  @override
  Widget build(BuildContext context) {
    final results = [for (final r in _rules) r.test(password)];
    final passed = results.where((ok) => ok).length;
    final meterColor = passed >= 3
        ? AppColors.success
        : (passed == 2 ? AppColors.warning : AppColors.error);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.sheet),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    for (var i = 0; i < _rules.length; i++)
                      Expanded(
                        child: Container(
                          height: 6,
                          margin: EdgeInsets.only(
                            right: i == _rules.length - 1 ? 0 : 4,
                          ),
                          decoration: BoxDecoration(
                            color: i < passed ? meterColor : AppColors.border,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                _verdict(passed),
                style: AppText.labelLarge.copyWith(color: meterColor),
              ),
            ],
          ),
          const SizedBox(height: 14),
          for (final (i, rule) in _rules.indexed)
            Padding(
              padding: EdgeInsets.only(bottom: i == _rules.length - 1 ? 0 : 10),
              child: Row(
                children: [
                  Icon(
                    results[i] ? AppIcons.checkCircle : AppIcons.radioOff,
                    size: 20,
                    color: results[i] ? AppColors.success : AppColors.faint,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    rule.label,
                    style: AppText.bodyMedium.copyWith(
                      fontWeight: FontWeight.w600,
                      color: results[i] ? AppColors.heading : AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
