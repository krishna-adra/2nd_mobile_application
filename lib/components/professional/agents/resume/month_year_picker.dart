import 'package:flutter/material.dart';

import '../../../../models/professional/resume_builder/resume_dates.dart';
import '../../../../stylesheet/app_colors.dart';
import '../../../../stylesheet/app_text.dart';

/// Month and year as two dropdowns: easier than a calendar for a month-level
/// date (web `MonthYearPicker`).
class MonthYearPicker extends StatelessWidget {
  const MonthYearPicker({
    super.key,
    required this.label,
    required this.months,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  final String label;
  final List<String> months;
  final MonthYear value;
  final ValueChanged<MonthYear> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final years = yearOptions();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppText.bodyMedium.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                key: ValueKey('$label-month-${value.month}'),
                isExpanded: true,
                initialValue: value.month.isEmpty ? null : value.month,
                hint: const Text('Month'),
                decoration: _decoration(label: '$label month'),
                items: [
                  for (var i = 0; i < months.length; i++)
                    DropdownMenuItem(value: '$i', child: Text(months[i])),
                ],
                onChanged: enabled
                    ? (v) => onChanged(value.copyWith(month: v ?? ''))
                    : null,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: DropdownButtonFormField<String>(
                key: ValueKey('$label-year-${value.year}'),
                isExpanded: true,
                initialValue: value.year.isEmpty ? null : value.year,
                hint: const Text('Year'),
                decoration: _decoration(label: '$label year'),
                items: [
                  for (final y in years)
                    DropdownMenuItem(value: '$y', child: Text('$y')),
                ],
                onChanged: enabled
                    ? (v) => onChanged(value.copyWith(year: v ?? ''))
                    : null,
              ),
            ),
          ],
        ),
      ],
    );
  }

  InputDecoration _decoration({required String label}) => InputDecoration(
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
    border: const OutlineInputBorder(),
    enabledBorder: const OutlineInputBorder(
      borderSide: BorderSide(color: AppColors.borderStrong),
    ),
    semanticCounterText: label,
  );
}
