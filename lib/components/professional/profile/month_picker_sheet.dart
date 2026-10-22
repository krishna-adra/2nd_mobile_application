import 'package:flutter/material.dart';

import '../../../models/common/json_read.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

const int _kYearsBack = 70;
const int _kYearsAhead = 10;
const int _kMonthsInYear = 12;
const int _kColumns = 4;

/// Bottom sheet to pick a month and year (the web's `<input type="month">`).
/// Resolves to `YYYY-MM`, or null when dismissed.
class MonthPickerSheet extends StatefulWidget {
  const MonthPickerSheet({super.key, required this.initial});

  /// Current value as `YYYY-MM`; empty starts on the current month.
  final String initial;

  static Future<String?> show(
    BuildContext context, {
    required String initial,
  }) => showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (_) => MonthPickerSheet(initial: initial),
  );

  @override
  State<MonthPickerSheet> createState() => _MonthPickerSheetState();
}

class _MonthPickerSheetState extends State<MonthPickerSheet> {
  late int _year;
  late int? _month;

  @override
  void initState() {
    super.initState();
    final parts = widget.initial.split('-');
    final now = DateTime.now();
    _year = int.tryParse(parts.first) ?? now.year;
    _month = parts.length > 1 ? int.tryParse(parts[1]) : null;
  }

  void _changeYear(int delta) {
    final next = _year + delta;
    final thisYear = DateTime.now().year;
    if (next < thisYear - _kYearsBack || next > thisYear + _kYearsAhead) return;
    setState(() => _year = next);
  }

  void _pick(int month) => Navigator.pop(
    context,
    '${_year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}',
  );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.gutter,
          0,
          AppSpacing.gutter,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  tooltip: 'Previous year',
                  onPressed: () => _changeYear(-1),
                  icon: const Icon(AppIcons.chevronLeft),
                ),
                Text('$_year', style: AppText.titleMedium),
                IconButton(
                  tooltip: 'Next year',
                  onPressed: () => _changeYear(1),
                  icon: const Icon(AppIcons.chevronRight),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            GridView.count(
              shrinkWrap: true,
              crossAxisCount: _kColumns,
              mainAxisSpacing: AppSpacing.xs,
              crossAxisSpacing: AppSpacing.xs,
              childAspectRatio: 1.9,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (var m = 1; m <= _kMonthsInYear; m++)
                  _MonthCell(
                    label: monthName(m),
                    isSelected: m == _month,
                    onTap: () => _pick(m),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthCell extends StatelessWidget {
  const _MonthCell({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: isSelected ? AppColors.primary : AppColors.surface,
        borderRadius: AppRadius.controlRadius,
        child: InkWell(
          borderRadius: AppRadius.controlRadius,
          onTap: onTap,
          child: Center(
            child: Text(
              label,
              style: AppText.labelLarge.copyWith(
                color: isSelected ? AppColors.white : AppColors.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
