/// What happened after a registration request.
class BookingOutcome {
  const BookingOutcome({this.paymentUrl});

  /// Hosted checkout address for paid listings; null when the seat is confirmed.
  final String? paymentUrl;

  bool get needsPayment => paymentUrl != null;
}
