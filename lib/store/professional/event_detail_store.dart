import 'package:flutter/foundation.dart';

import '../../models/professional/booking_outcome.dart';
import '../../models/professional/event_detail.dart';
import '../../models/professional/event_session.dart';
import '../../services/api/api_exception.dart';
import '../../services/professional/learning_service.dart';
import '../../validate/professional/book_and_pay_validator.dart';

const String _gatewayRazorpay = 'razorpay';
const String _gatewayStripe = 'stripe';

/// One opened listing: its details, the chosen slot and the registration call.
class EventDetailStore extends ChangeNotifier {
  EventDetailStore(this._service, this.slug);

  final LearningService _service;
  final String slug;

  EventDetail? _detail;
  EventSession? _slot;
  bool _loading = false;
  bool _registering = false;
  String? _error;
  String? _actionError;

  EventDetail? get detail => _detail;
  EventSession? get selectedSlot => _slot;
  bool get isLoading => _loading;
  bool get isRegistering => _registering;
  String? get error => _error;

  /// Message from the last failed registration, for a toast.
  String? get actionError => _actionError;

  Future<void> load({required String pageFrom}) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _detail = await _service.fetchEventDetail(slug, pageFrom: pageFrom);
    } on ApiException catch (e) {
      _error = e.message;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void selectSlot(EventSession? slot) {
    _slot = slot;
    notifyListeners();
  }

  /// Registers for the listing (web: `handle_learning_event_book_and_pay`).
  /// Returns null with [actionError] set when validation or the request fails.
  Future<BookingOutcome?> register({required bool isIndian}) async {
    final detail = _detail;
    if (detail == null) return null;
    final gateway = isIndian ? _gatewayRazorpay : _gatewayStripe;
    final slotIndex = detail.isOpenCalendar ? _slot?.index : null;
    final errors = validateBookAndPay(
      listingId: detail.listingId,
      slug: slug,
      isFree: detail.pricing.isFree,
      inrFinal: detail.pricing.inrFinal,
      usdFinal: detail.pricing.usdFinal,
      eventTitle: detail.title,
      paymentGateway: gateway,
      isOpenCalendar: detail.isOpenCalendar,
      slotIndex: slotIndex,
    );
    if (errors.isNotEmpty) {
      _actionError = errors.values.first;
      notifyListeners();
      return null;
    }

    _registering = true;
    _actionError = null;
    notifyListeners();
    try {
      final url = await _service.register({
        'listing_id': detail.listingId,
        'slug': slug,
        'is_free': detail.pricing.isFree,
        'inr_final': detail.pricing.inrFinal,
        'usd_final': detail.pricing.usdFinal,
        'event_title': detail.title,
        'payment_gateway': gateway,
        'is_open_calendar': detail.isOpenCalendar,
        'slot_index': slotIndex ?? '',
      });
      return BookingOutcome(paymentUrl: url);
    } on ApiException catch (e) {
      _actionError = e.message;
      return null;
    } finally {
      _registering = false;
      notifyListeners();
    }
  }
}
