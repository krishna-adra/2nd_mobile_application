import 'package:flutter/material.dart';

import '../../../models/professional/event_session.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/chips/meta_pill.dart';
import '../../common/layout/section_header.dart';

const int _kPreviewCount = 3;

/// Upcoming sessions of a recurring or open-calendar event, with IST and EST
/// start times and each slot's booking state.
class EventSessionsSection extends StatefulWidget {
  const EventSessionsSection({
    super.key,
    required this.sessions,
    required this.isOpenCalendar,
  });

  final List<EventSession> sessions;
  final bool isOpenCalendar;

  @override
  State<EventSessionsSection> createState() => _EventSessionsSectionState();
}

class _EventSessionsSectionState extends State<EventSessionsSection> {
  bool _expanded = false;

  void _toggle() => setState(() => _expanded = !_expanded);

  @override
  Widget build(BuildContext context) {
    final sessions = widget.sessions;
    final canCollapse = sessions.length > _kPreviewCount;
    final visible = canCollapse && !_expanded
        ? sessions.take(_kPreviewCount)
        : sessions;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Session details',
          actionLabel: canCollapse
              ? (_expanded ? 'Show less' : 'See all ${sessions.length}')
              : null,
          onAction: _toggle,
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final session in visible) ...[
          _SessionTile(session: session, isOpenCalendar: widget.isOpenCalendar),
          const SizedBox(height: AppSpacing.xs),
        ],
      ],
    );
  }
}

class _SessionTile extends StatelessWidget {
  const _SessionTile({required this.session, required this.isOpenCalendar});

  final EventSession session;
  final bool isOpenCalendar;

  String get _title =>
      session.title.isEmpty ? 'Slot ${session.index}' : session.title;

  @override
  Widget build(BuildContext context) {
    final unavailable =
        session.isBooked || (isOpenCalendar && session.isFullyBooked);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: AppRadius.controlRadius,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(_title, style: AppText.titleSmall)),
              MetaPill(
                label: session.isBooked
                    ? 'Booked'
                    : (unavailable
                          ? 'Not available'
                          : 'Session ${session.index}'),
                background: unavailable
                    ? AppColors.successTint
                    : AppColors.white,
                foreground: unavailable ? AppColors.success : AppColors.subtle,
              ),
            ],
          ),
          if (session.description.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              session.description,
              style: AppText.bodyMedium.copyWith(fontSize: 12),
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          Text(session.istStart, style: AppText.labelLarge),
          const SizedBox(height: AppSpacing.xxs),
          Text(session.estStart, style: AppText.bodySmall),
        ],
      ),
    );
  }
}
