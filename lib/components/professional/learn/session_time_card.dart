import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../models/professional/event_session.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';
import 'pill_chip.dart';

/// "Pick a time · Thu 22 Oct" card with one chip per slot of the chosen date.
class SessionTimeCard extends StatelessWidget {
  const SessionTimeCard({
    super.key,
    required this.date,
    required this.slots,
    required this.selected,
    required this.onSelected,
  });

  final String date;
  final List<EventSession> slots;
  final EventSession? selected;
  final ValueChanged<EventSession?> onSelected;

  String _clock(String hhmm) =>
      DateFormat('h:mm a').format(DateTime.parse('2000-01-01T$hhmm:00'));

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              'Pick a time · ${DateFormat('EEE d MMM').format(DateTime.parse(date))}',
              style: AppText.titleMedium.copyWith(height: 1.3),
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Wrap(
            spacing: AppSpacing.xs,
            children: [
              for (final slot in slots)
                PillChip(
                  label: _clock(slot.startTime),
                  isSelected: selected?.index == slot.index,
                  isEnabled: !slot.isBooked && !slot.isFullyBooked,
                  onTap: () => onSelected(slot),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
