import 'dart:async';

import 'package:flutter/material.dart';

import '../../../components/common/skeleton/detail_skeleton.dart';

import 'package:provider/provider.dart';

import '../../../components/professional/learn/event_detail_view.dart';
import '../../../components/professional/learn/event_questions_sheet.dart';
import '../../../components/professional/learn/load_state_view.dart';
import '../../../components/professional/learn/sub_page_header.dart';
import '../../../models/professional/event_detail.dart';
import '../../../models/professional/learning_listing.dart';
import '../../../services/professional/learning_service.dart';
import '../../../store/professional/event_detail_store.dart';
import '../../../store/professional/pricing_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../utils/external_link.dart';
import 'learn_routes.dart';

const String _pageFromDetails = 'event_details';

/// Listing detail. Internal listings load from `/get_listing_view`; external
/// events are shown from the card data and register on the website.
class EventDetailScreen extends StatelessWidget {
  const EventDetailScreen({super.key, required this.listing});

  final LearningListing listing;

  @override
  Widget build(BuildContext context) {
    final slug = listing.slug;
    if (listing.isExternal || slug == null) {
      return _ExternalEvent(listing: listing);
    }
    return ChangeNotifierProvider(
      create: (context) =>
          EventDetailStore(context.read<LearningService>(), slug),
      child: const _InternalEvent(),
    );
  }
}

class _ExternalEvent extends StatelessWidget {
  const _ExternalEvent({required this.listing});

  final LearningListing listing;

  @override
  Widget build(BuildContext context) {
    return EventDetailView(
      detail: EventDetail.fromListing(listing),
      isIndian: context.watch<PricingStore>().isIndianUser,
      onRegister: () => openUrl(
        context,
        listing.registrationUrl,
        failureMessage: 'Registration could not be opened.',
      ),
    );
  }
}

class _InternalEvent extends StatefulWidget {
  const _InternalEvent();

  @override
  State<_InternalEvent> createState() => _InternalEventState();
}

class _InternalEventState extends State<_InternalEvent> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<EventDetailStore>().load(pageFrom: _pageFromDetails);
      }
    });
  }

  /// Register: events with questions collect the answers in the Navi chat
  /// first (web: offcanvas), then both paths continue to the booking page.
  Future<void> _handleRegister(EventDetailStore store) async {
    final detail = store.detail;
    if (detail == null) return;
    final service = context.read<LearningService>();
    unawaited(service.notifyChatbotOpened(detail.listingId));
    if (detail.hasQuestions) {
      final saved = await showEventQuestionsSheet(
        context,
        listingId: detail.listingId,
        slug: store.slug,
        questions: detail.questions,
        isFree: detail.pricing.isFree,
      );
      if (!saved || !mounted) return;
    }
    await _openBooking(store);
  }

  Future<void> _openBooking(EventDetailStore store) async {
    await Navigator.pushNamed(
      context,
      LearnRoutes.bookPay,
      arguments: store.slug,
    );
    if (mounted) await store.load(pageFrom: _pageFromDetails);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<EventDetailStore>();
    final detail = store.detail;
    if (detail != null) {
      return EventDetailView(
        detail: detail,
        isIndian: context.watch<PricingStore>().isIndianUser,
        onRegister: () => _handleRegister(store),
        onRefresh: () => store.load(pageFrom: _pageFromDetails),
        failure: () => store.error,
      );
    }
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          const SubPageHeader(title: 'Event'),
          Expanded(
            child: LoadStateView(
              loadingView: const DetailSkeleton(),
              isLoading: store.isLoading || store.error == null,
              hasData: false,
              error: store.error,
              onRetry: () => store.load(pageFrom: _pageFromDetails),
              onRefresh: () => store.load(pageFrom: _pageFromDetails),
              emptyTitle: 'Event not found',
              emptyMessage: 'This session may no longer be available.',
              builder: (_) => const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }
}
