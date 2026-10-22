/// `ApiException.code` for failures caused by the network itself (no route, DNS, timeout).
const int kNetworkErrorCode = -2;
const String kNetworkErrorMessage =
    'You are offline. Check your connection and try again.';

/// Raised when the backend answers with `error_code != 0` or the request fails.
class ApiException implements Exception {
  const ApiException(this.message, {this.code = -1});

  final String message;
  final int code;

  /// 401 after the refresh attempt already failed: the session is over.
  bool get isUnauthorized => code == 401;

  @override
  String toString() => message;
}
