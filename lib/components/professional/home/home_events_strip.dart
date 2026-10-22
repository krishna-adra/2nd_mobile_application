import 'package:flutter/material.dart';

import '../../../models/professional/home_data.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../common/layout/section_header.dart';
import 'home_event_card.dart';
import 'horizontal_strip.dart';

const int _kMaxEvents = 6;
const double _kPeek = 24;

/// "Upcoming events" section built from the home payload's learning posts.
/// A single event fills the width; several scroll sideways with a peek of
/// the next card. Renders nothing when there are none.
class HomeEventsStrip extends StatelessWidget {
  const HomeEventsStrip({
    super.key,
    required this.events,
    required this.onSeeAll,
    required this.onOpen,
  });

  final List<HomeEvent> events;
  final VoidCallback onSeeAll;
  final ValueChanged<HomeEvent> onOpen;

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) return const SizedBox.shrink();
    final shown = events.take(_kMaxEvents).toList();
    final fullWidth = MediaQuery.sizeOf(context).width - AppSpacing.gutter * 2;
    final cardWidth = shown.length > 1 ? fullWidth - _kPeek : fullWidth;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.section),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: AppSpacing.screenPadding,
            child: SectionHeader(
              title: 'Upcoming events',
              actionLabel: 'See all',
              onAction: onSeeAll,
            ),
          ),
          HorizontalStrip(
            children: [
              for (final event in shown)
                HomeEventCard(
                  event: event,
                  width: cardWidth,
                  onTap: () => onOpen(event),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
