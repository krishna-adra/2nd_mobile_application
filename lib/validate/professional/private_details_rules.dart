/// Checks of the Private Profile Details form, with the web's messages
/// (`Resume_builder_private_details`).
const String kPayNotNumberError = 'Please enter the pay as a number.';
const String kPayMaxBelowMinError =
    'The maximum cannot be lower than the minimum.';

/// The notice options of the form: a stored value that is not in the list is
/// shown first so it is not lost.
List<String> noticeOptionsFor(String current, List<String> options) =>
    current.isNotEmpty && !options.contains(current)
    ? [current, ...options]
    : options;

/// Result of [checkPay]: either [error] or the numbers (null when left empty).
typedef PayCheck = ({num? low, num? high, String? error});

/// Reads the minimum and maximum pay fields. Empty is allowed; text that is
/// not a number or is negative, and a maximum below the minimum, are errors.
PayCheck checkPay(String minText, String maxText) {
  final lowText = minText.trim();
  final highText = maxText.trim();
  final low = lowText.isEmpty ? null : num.tryParse(lowText);
  final high = highText.isEmpty ? null : num.tryParse(highText);
  bool bad(String text, num? value) =>
      text.isNotEmpty && (value == null || value.isNaN || value < 0);
  if (bad(lowText, low) || bad(highText, high)) {
    return (low: null, high: null, error: kPayNotNumberError);
  }
  if (low != null && high != null && high < low) {
    return (low: low, high: high, error: kPayMaxBelowMinError);
  }
  return (low: low, high: high, error: null);
}
