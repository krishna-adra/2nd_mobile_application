import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../models/professional/event_detail.dart';
import '../../../models/professional/event_session.dart';
import '../../../stylesheet/app_text.dart';
import 'price_text.dart';

/// Price with the chosen slot ("22 Oct · 6:00 PM IST") beneath it, at the
/// left of the booking bar.
class BookingPriceBlock extends StatelessWidget {
  const BookingPriceBlock({
    super.key,
    required this.detail,
    required this.slot,
    required this.isIndian,
  });

  final EventDetail detail;
  final EventSession? slot;
  final bool isIndian;

  String? get _caption {
    final s = slot;
    if (s != null) {
      return '${DateFormat('d MMM').format(DateTime.parse(s.date))} · ${s.istTime}';
    }
    if (detail.isOpenCalendar || detail.sessions.isEmpty) return null;
    return detail.sessions.first.istStart;
  }

  @override
  Widget build(BuildContext context) {
    final caption = _caption;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        PriceText(pricing: detail.pricing, isIndian: isIndian, fontSize: 18),
        if (caption != null) Text(caption, style: AppText.bodySmall),
      ],
    );
  }
}
