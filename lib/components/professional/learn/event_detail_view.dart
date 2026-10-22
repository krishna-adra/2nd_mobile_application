import 'package:flutter/material.dart';

import '../../../models/professional/event_detail.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/layout/app_refresh.dart';
import 'bottom_action_bar.dart';
import 'event_audience_section.dart';
import 'event_chips.dart';
import 'event_hero.dart';
import 'event_media_section.dart';
import 'event_meta_tiles.dart';
import 'event_price_block.dart';
import 'event_sessions_section.dart';
import 'event_text_section.dart';

const double _kSheetRadius = 28;
const double _kSheetOverlap = 32;
const double _kTitleGap = 14;

/// Event detail page body and registration bar (web: learning event page).
/// [onRegister] runs for the primary action, whether that books a seat or
/// opens the external registration.
class EventDetailView extends StatelessWidget {
  const EventDetailView({
    super.key,
    required this.detail,
    required this.isIndian,
    required this.onRegister,
    this.onRefresh,
    this.failure,
  });

  final EventDetail detail;
  final bool isIndian;
  final VoidCallback onRegister;

  /// Pull-to-refresh for internal listings (they load from an endpoint).
  final Future<void> Function()? onRefresh;
  final String? Function()? failure;

  Widget _refreshable(Widget body) => onRefresh == null
      ? body
      : AppRefresh(onRefresh: onRefresh!, failure: failure, child: body);

  ({String label, bool enabled}) get _action {
    if (detail.isExternal) return (label: 'Register on website', enabled: true);
    if (detail.hasEnded) return (label: 'Registration ended', enabled: false);
    if (detail.isRegistered) return (label: 'Registered', enabled: false);
    if (detail.isFullyBooked) {
      return (label: 'No slots available', enabled: false);
    }
    return (label: 'Register', enabled: true);
  }

  @override
  Widget build(BuildContext context) {
    final action = _action;
    return Scaffold(
      backgroundColor: AppColors.white,
      body: _refreshable(
        SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Stack(
            children: [
              EventHero(image: detail.coverImage),
              Padding(
                padding: const EdgeInsets.only(
                  top: kEventHeroHeight - _kSheetOverlap,
                ),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.gutter,
                    AppSpacing.lg,
                    AppSpacing.gutter,
                    AppSpacing.xl,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(_kSheetRadius),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      EventChips(detail: detail),
                      const SizedBox(height: _kTitleGap),
                      Semantics(
                        header: true,
                        child: Text(
                          detail.title,
                          style: AppText.displaySmall.copyWith(
                            height: 1.15,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.gutter),
                      EventMetaTiles(detail: detail),
                      if (detail.description.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.gutter),
                        EventTextSection(
                          title: 'About this session',
                          body: detail.description,
                        ),
                      ],
                      if (detail.audience.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.gutter),
                        EventAudienceSection(audience: detail.audience),
                      ],
                      if (detail.media.isVisible) ...[
                        const SizedBox(height: AppSpacing.gutter),
                        EventMediaSection(media: detail.media),
                      ],
                      if (!detail.isOneTime && detail.sessions.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.gutter),
                        EventSessionsSection(
                          sessions: detail.sessions,
                          isOpenCalendar: detail.isOpenCalendar,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomActionBar(
        label: action.label,
        onPressed: action.enabled ? onRegister : null,
        leading: EventPriceBlock(detail: detail, isIndian: isIndian),
      ),
    );
  }
}
