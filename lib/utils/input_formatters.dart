import 'package:flutter/services.dart';

const int _kMaxPastedDigits = 15;
final RegExp _nonDigits = RegExp(r'\D');
final RegExp _nonPhoneCharacters = RegExp(r'[^0-9+]');

/// Keeps only digits and truncates (never rejects) to [maxLength]. A pasted
/// "98 765-43210" becomes "9876543210". When a paste is longer than the limit
/// the last digits are kept so a leading country code falls away.
class DigitsOnlyFormatter extends TextInputFormatter {
  const DigitsOnlyFormatter({this.maxLength = _kMaxPastedDigits});

  final int maxLength;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(_nonDigits, '');
    if (digits == newValue.text && digits.length <= maxLength) return newValue;
    final isPaste = newValue.text.length - oldValue.text.length > 1;
    final kept = digits.length <= maxLength
        ? digits
        : (isPaste
              ? digits.substring(digits.length - maxLength)
              : digits.substring(0, maxLength));
    return TextEditingValue(
      text: kept,
      selection: TextSelection.collapsed(offset: kept.length),
    );
  }
}

/// Phone entry that accepts a pasted number with spaces, dashes or brackets
/// ("+91 (987) 654-3210"): everything except digits and a leading "+" is
/// stripped instead of rejecting the paste.
class PhoneCharactersFormatter extends TextInputFormatter {
  const PhoneCharactersFormatter({this.maxLength = _kMaxPastedDigits + 1});

  final int maxLength;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final stripped = newValue.text.replaceAll(_nonPhoneCharacters, '');
    final plusAtStart = stripped.startsWith('+') ? '+' : '';
    final cleaned = plusAtStart + stripped.replaceAll('+', '');
    final kept = cleaned.length > maxLength
        ? cleaned.substring(0, maxLength)
        : cleaned;
    if (kept == newValue.text) return newValue;
    return TextEditingValue(
      text: kept,
      selection: TextSelection.collapsed(offset: kept.length),
    );
  }
}

/// Truncates text to [maxLength] characters; a longer paste is cut, not refused.
class TruncatingFormatter extends TextInputFormatter {
  const TruncatingFormatter(this.maxLength);

  final int maxLength;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.length <= maxLength) return newValue;
    final kept = newValue.text.substring(0, maxLength);
    return TextEditingValue(
      text: kept,
      selection: TextSelection.collapsed(offset: kept.length),
    );
  }
}
