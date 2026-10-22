import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../models/professional/event_detail.dart';
import '../../../models/professional/event_session.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';

/// Booking summary: service, partner, chosen slot and session count
/// (web: `BookingSummaryRow`s). Rows with no value are skipped.
class BookingSummaryCard extends StatelessWidget {
  const BookingSummaryCard({
    super.key,
    required this.detail,
    required this.slot,
  });

  final EventDetail detail;
  final EventSession? slot;

  String get _sessionCount {
    final count = detail.sessions.length;
    return count == 0 ? '' : '$count ${count == 1 ? 'Session' : 'Sessions'}';
  }

  String get _slotLabel {
    final s = slot;
    if (s == null) return '';
    return '${DateFormat('EEE d MMM').format(DateTime.parse(s.date))} · ${s.istTime}';
  }

  @override
  Widget build(BuildContext context) {
    final rows = <(String, String)>[
      ('Service', detail.title),
      ('Partner', detail.partner),
      if (detail.isOpenCalendar)
        ('Slot', _slotLabel)
      else
        ('No. of sessions', _sessionCount),
      if (!detail.isOpenCalendar && detail.sessions.isNotEmpty)
        ('Starts', detail.sessions.first.istStart),
    ].where((r) => r.$2.isNotEmpty).toList();

    return SurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: const Text('Booking summary', style: AppText.titleMedium),
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final (label, value) in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: Text(label, style: AppText.bodySmall)),
                  const SizedBox(width: AppSpacing.md),
                  Flexible(
                    flex: 2,
                    child: Text(
                      value,
                      textAlign: TextAlign.end,
                      style: AppText.labelLarge.copyWith(color: AppColors.ink),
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
