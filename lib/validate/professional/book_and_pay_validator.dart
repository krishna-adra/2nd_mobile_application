import '../common/validators.dart';

/// Port of `validate/book_and_pay_validator.js`: checks a booking before it
/// is sent to `/register_for_listing`. Messages match the web.
FormErrors validateBookAndPay({
  required int listingId,
  required String slug,
  required bool isFree,
  required num inrFinal,
  required num usdFinal,
  required String eventTitle,
  required String paymentGateway,
  required bool isOpenCalendar,
  int? slotIndex,
}) {
  final errors = <String, String>{};
  if (listingId == 0) errors['listing_id'] = 'Listing id is required';
  if (slug.isEmpty) errors['slug'] = 'slug is required';
  if (!isFree && inrFinal == 0) {
    errors['inr_final'] = 'Inr final amount is required';
  }
  if (!isFree && usdFinal == 0) {
    errors['usd_final'] = 'USD final amount is required';
  }
  if (eventTitle.isEmpty) errors['event_title'] = 'Event title is required';
  if (paymentGateway.isEmpty) {
    errors['payment_gateway'] = 'Payment gateway is required';
  }
  if (isOpenCalendar && slotIndex == null) {
    errors['slot_index'] = 'Slot is required';
  }
  return errors;
}
