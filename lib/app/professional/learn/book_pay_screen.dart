import 'package:flutter/material.dart';

import '../../../components/common/layout/app_refresh.dart';
import '../../../components/common/skeleton/detail_skeleton.dart';

import 'package:provider/provider.dart';

import '../../../components/common/cards/surface_card.dart';
import '../../../components/professional/learn/booking_confirmation.dart';
import '../../../components/professional/learn/booking_event_card.dart';
import '../../../components/professional/learn/booking_summary_card.dart';
import '../../../components/professional/learn/bottom_action_bar.dart';
import '../../../components/professional/learn/load_state_view.dart';
import '../../../components/professional/learn/booking_price_block.dart';
import '../../../components/professional/learn/session_calendar.dart';
import '../../../components/professional/learn/sub_page_header.dart';
import '../../../components/professional/pricing/payment_handoff_sheet.dart';
import '../../../models/professional/event_detail.dart';
import '../../../services/professional/learning_service.dart';
import '../../../store/professional/event_detail_store.dart';
import '../../../store/professional/pricing_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../utils/toast.dart';

const String _pageFromBooking = 'book_and_pay';
const String _fallbackError = 'Something went wrong. Please try again.';

/// Register (free) or register and pay (paid) for a listing
/// (web: `book_and_pay` page).
class BookPayScreen extends StatelessWidget {
  const BookPayScreen({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) =>
          EventDetailStore(context.read<LearningService>(), slug),
      child: const _BookPayBody(),
    );
  }
}

class _BookPayBody extends StatefulWidget {
  const _BookPayBody();

  @override
  State<_BookPayBody> createState() => _BookPayBodyState();
}

class _BookPayBodyState extends State<_BookPayBody> {
  bool _confirmed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<EventDetailStore>().load(pageFrom: _pageFromBooking);
      }
    });
  }

  /// Pull-to-refresh refetches the listing only while the form is untouched
  /// (no slot chosen yet), so a refresh never drops the user's choice.
  Future<void> _pull(EventDetailStore store) async {
    if (store.selectedSlot != null) return;
    await store.load(pageFrom: _pageFromBooking);
  }

  Future<void> _pay(EventDetailStore store, bool isIndian) async {
    final outcome = await store.register(isIndian: isIndian);
    if (!mounted) return;
    if (outcome == null) {
      showToast(context, store.actionError ?? _fallbackError);
    } else if (outcome.needsPayment) {
      await showPaymentHandoffSheet(
        context,
        url: outcome.paymentUrl!,
        title: 'Complete your payment',
      );
    } else {
      setState(() => _confirmed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<EventDetailStore>();
    final isIndian = context.watch<PricingStore>().isIndianUser;
    final detail = store.detail;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          const SubPageHeader(title: 'Book your session'),
          Expanded(
            child: _confirmed && detail != null
                ? BookingConfirmation(
                    title: detail.title,
                    onDone: () => Navigator.pop(context),
                  )
                : LoadStateView(
                    loadingView: const DetailSkeleton(),
                    isLoading: detail == null && store.error == null,
                    hasData: detail != null,
                    error: store.error,
                    onRetry: () => store.load(pageFrom: _pageFromBooking),
                    onRefresh: () => _pull(store),
                    emptyTitle: 'Event not found',
                    emptyMessage: 'This session may no longer be available.',
                    builder: (_) => AppRefresh(
                      onRefresh: () => _pull(store),
                      failure: () => store.error,
                      child: _Form(detail: detail!, store: store),
                    ),
                  ),
          ),
          if (detail != null && !_confirmed)
            _PayBar(
              detail: detail,
              store: store,
              isIndian: isIndian,
              onPay: () => _pay(store, isIndian),
            ),
        ],
      ),
    );
  }
}

class _Form extends StatelessWidget {
  const _Form({required this.detail, required this.store});

  final EventDetail detail;
  final EventDetailStore store;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        AppSpacing.md,
        AppSpacing.gutter,
        AppSpacing.lg,
      ),
      children: [
        BookingEventCard(detail: detail),
        const SizedBox(height: AppSpacing.cardGap),
        if (detail.isOpenCalendar && detail.sessions.isNotEmpty)
          SessionCalendar(
            sessions: detail.sessions,
            selected: store.selectedSlot,
            onSelected: store.selectSlot,
          )
        else if (!detail.isOpenCalendar)
          const SurfaceCard(
            child: Text(
              'This registration confirms your seat for the selected programme. After registration, you will receive the full session schedule and joining details by email.',
              style: AppText.bodyMedium,
            ),
          ),
        if (!detail.isOpenCalendar) ...[
          const SizedBox(height: AppSpacing.cardGap),
          BookingSummaryCard(detail: detail, slot: store.selectedSlot),
        ],
      ],
    );
  }
}

class _PayBar extends StatelessWidget {
  const _PayBar({
    required this.detail,
    required this.store,
    required this.isIndian,
    required this.onPay,
  });

  final EventDetail detail;
  final EventDetailStore store;
  final bool isIndian;
  final VoidCallback onPay;

  bool get _canPay =>
      !detail.isFullyBooked &&
      !detail.hasEnded &&
      (!detail.isOpenCalendar || store.selectedSlot != null);

  String get _label {
    if (detail.hasEnded) return 'Registration ended';
    if (detail.isFullyBooked) return 'No slots available';
    return detail.pricing.isFree ? 'Confirm & register' : 'Pay now';
  }

  @override
  Widget build(BuildContext context) {
    return BottomActionBar(
      label: _label,
      isLoading: store.isRegistering,
      onPressed: _canPay ? onPay : null,
      leading: BookingPriceBlock(
        detail: detail,
        slot: store.selectedSlot,
        isIndian: isIndian,
      ),
    );
  }
}
