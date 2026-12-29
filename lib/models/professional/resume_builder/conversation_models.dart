import '../../common/json_read.dart';

const Map<String, String> _kCurrencySymbols = {
  'INR': '₹',
  'USD': r'$',
  'EUR': '€',
  'GBP': '£',
  'AUD': r'A$',
  'CAD': r'CA$',
};

/// One pay figure the way the web's compact currency format shows it:
/// "$140K", "₹1.5M"; currencies without a symbol keep their code
/// ("AED140K"). One decimal at most, no trailing ".0".
String formatCompactPay(num value, String currency) {
  final code = currency.isEmpty ? 'INR' : currency;
  final symbol = _kCurrencySymbols[code] ?? code;
  final sign = value < 0 ? '-' : '';
  var scaled = value.abs().toDouble();
  const suffixes = ['', 'K', 'M', 'B', 'T'];
  var tier = 0;
  while (scaled >= 1000 && tier < suffixes.length - 1) {
    scaled /= 1000;
    tier++;
  }
  var rounded = (scaled * 10).round() / 10;
  // 999.96K rounds to 1000K, which reads as 1M.
  if (rounded >= 1000 && tier < suffixes.length - 1) {
    rounded /= 1000;
    tier++;
  }
  final text = rounded == rounded.roundToDouble()
      ? rounded.toInt().toString()
      : rounded.toString();
  return '$sign$symbol$text${suffixes[tier]}';
}

/// One earlier conversation with Navi (newest first in the list).
class ResumeConversation {
  const ResumeConversation({
    required this.sessionId,
    required this.started,
    required this.status,
    required this.statusLabel,
    required this.lastActive,
    required this.messageCount,
    required this.summary,
    required this.deletesOn,
  });

  factory ResumeConversation.fromJson(Map<String, dynamic> json) =>
      ResumeConversation(
        sessionId: readString(json, 'session_id'),
        started: readString(json, 'started'),
        status: readString(json, 'status'),
        statusLabel: readString(json, 'status_label'),
        lastActive: readString(json, 'last_active'),
        messageCount: readInt(json, 'message_count'),
        summary: readString(json, 'summary'),
        deletesOn: readString(json, 'deletes_on'),
      );

  final String sessionId;
  final String started;
  final String status;
  final String statusLabel;
  final String lastActive;
  final int messageCount;
  final String summary;

  /// "This chat is kept until ..." date; empty when not shown.
  final String deletesOn;
}

/// One read-only message of an earlier conversation.
class ConversationMessage {
  const ConversationMessage({
    required this.isUser,
    required this.content,
    required this.cardType,
    required this.cardPath,
  });

  factory ConversationMessage.fromJson(Map<String, dynamic> json) {
    final card = json['card'];
    final Map<String, dynamic> cardMap = card is Map<String, dynamic>
        ? card
        : <String, dynamic>{};
    return ConversationMessage(
      isUser: json['role'] == 'user',
      content: readString(json, 'content'),
      cardType: readString(cardMap, 'type'),
      cardPath: readString(cardMap, 'path'),
    );
  }

  final bool isUser;
  final String content;
  final String cardType;

  /// CDN path of a resume preview card; empty otherwise.
  final String cardPath;

  /// "Resume preview", "Profile check" or "Card"; empty without a card.
  String get cardLabel => cardType.isEmpty
      ? ''
      : switch (cardType) {
          'resume_preview' => 'Resume preview',
          'profile_check' => 'Profile check',
          _ => 'Card',
        };
}

/// Notice period and expected pay range (private to the professional).
class PrivateDetails {
  const PrivateDetails({
    required this.noticePeriod,
    required this.payMin,
    required this.payMax,
    required this.currency,
    required this.period,
  });

  factory PrivateDetails.fromJson(Map<String, dynamic> json) => PrivateDetails(
    noticePeriod: readString(json, 'notice_period'),
    payMin: json['pay_min'] is num ? json['pay_min'] as num : null,
    payMax: json['pay_max'] is num ? json['pay_max'] as num : null,
    currency: readString(json, 'currency').isEmpty
        ? 'INR'
        : readString(json, 'currency'),
    period: readString(json, 'period').isEmpty
        ? 'Year'
        : readString(json, 'period'),
  );

  static const empty = PrivateDetails(
    noticePeriod: '',
    payMin: null,
    payMax: null,
    currency: 'INR',
    period: 'Year',
  );

  final String noticePeriod;
  final num? payMin;
  final num? payMax;
  final String currency;
  final String period;

  /// "$140K - $160K a Year": compact figures in the profile's currency, a
  /// single figure when only one is set or both are equal; empty when no pay
  /// is set (web `pay_text`).
  String get payText {
    final low = payMin;
    final high = payMax;
    if (low == null && high == null) return '';
    final range = low != null && high != null && high != low
        ? '${formatCompactPay(low, currency)} - ${formatCompactPay(high, currency)}'
        : formatCompactPay((low ?? high)!, currency);
    return '$range a ${period.isEmpty ? 'Year' : period}';
  }

  Map<String, dynamic> toPayload() => {
    'notice_period': noticePeriod,
    'pay_min': payMin,
    'pay_max': payMax,
    'currency': currency,
    'period': period,
  };
}
