import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../models/professional/event_session.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';
import 'header_icon_button.dart';
import 'session_day_cell.dart';
import 'session_time_card.dart';

const double _kDayHeight = 40;
const double _kGridGap = 4;
const double _kNavSize = 36;
const double _kNavGap = 6;
const double _kWeekdayGap = 14;
const List<String> _weekdayInitials = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

/// Month grid of dates that have sessions, then the time slots of the chosen
/// date in a second card (web: `SessionCalendar`). Only months with sessions
/// can be visited.
class SessionCalendar extends StatefulWidget {
  const SessionCalendar({
    super.key,
    required this.sessions,
    required this.selected,
    required this.onSelected,
  });

  final List<EventSession> sessions;
  final EventSession? selected;
  final ValueChanged<EventSession?> onSelected;

  @override
  State<SessionCalendar> createState() => _SessionCalendarState();
}

class _SessionCalendarState extends State<SessionCalendar> {
  late String _month = widget.sessions.first.date.substring(0, 7);
  late String _date = widget.sessions.first.date;

  List<String> get _months =>
      (widget.sessions.map((s) => s.date.substring(0, 7)).toSet().toList()
        ..sort());

  void _moveMonth(int step) {
    final months = _months;
    final next = months.indexOf(_month) + step;
    if (next < 0 || next >= months.length) return;
    setState(() => _month = months[next]);
  }

  void _selectDate(String date) {
    setState(() => _date = date);
    widget.onSelected(null);
  }

  String _dateKey(int day) => '$_month-${day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final months = _months;
    final first = DateTime.parse('$_month-01');
    final daysInMonth = DateUtils.getDaysInMonth(first.year, first.month);
    final leading = first.weekday - DateTime.monday;
    final dates = {for (final s in widget.sessions) s.date};
    final today = DateUtils.dateOnly(DateTime.now());
    final slots = widget.sessions.where((s) => s.date == _date).toList();
    final monthIndex = months.indexOf(_month);

    return Column(
      children: [
        SurfaceCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        DateFormat('MMMM y').format(first),
                        style: AppText.titleMedium.copyWith(height: 1.3),
                      ),
                    ),
                  ),
                  HeaderIconButton(
                    icon: AppIcons.chevronLeft,
                    label: 'Previous month',
                    size: _kNavSize,
                    onPressed: monthIndex > 0 ? () => _moveMonth(-1) : null,
                  ),
                  const SizedBox(width: _kNavGap),
                  HeaderIconButton(
                    icon: AppIcons.chevronRight,
                    label: 'Next month',
                    size: _kNavSize,
                    onPressed: monthIndex < months.length - 1
                        ? () => _moveMonth(1)
                        : null,
                  ),
                ],
              ),
              const SizedBox(height: _kWeekdayGap),
              Row(
                children: [
                  for (final d in _weekdayInitials)
                    Expanded(
                      child: Center(
                        child: Text(
                          d,
                          style: AppText.bodySmall.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: _kGridGap),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                itemCount: leading + daysInMonth,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: DateTime.daysPerWeek,
                  mainAxisSpacing: _kGridGap,
                  crossAxisSpacing: _kGridGap,
                  mainAxisExtent: _kDayHeight,
                ),
                itemBuilder: (_, i) {
                  if (i < leading) return const SizedBox.shrink();
                  final day = i - leading + 1;
                  final key = _dateKey(day);
                  return SessionDayCell(
                    day: day,
                    isAvailable: dates.contains(key),
                    isSelected: _date == key,
                    isPast: DateTime.parse(key).isBefore(today),
                    onTap: () => _selectDate(key),
                  );
                },
              ),
            ],
          ),
        ),
        if (slots.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.cardGap),
          SessionTimeCard(
            date: _date,
            slots: slots,
            selected: widget.selected,
            onSelected: widget.onSelected,
          ),
        ],
      ],
    );
  }
}
