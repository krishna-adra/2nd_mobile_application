import '../api/api_exception.dart';
import '../api/api_response.dart';

const String _fallbackError = 'Something went wrong. Please try again.';

/// The learning, help and subscription endpoints answer `200` on success
/// where the rest of the API uses `0`.
extension LearningResponse on ApiResponse {
  bool get isOk => errorCode == 0 || errorCode == 200;

  /// The response payload, or an [ApiException] carrying the server message.
  dynamic requireData() {
    if (!isOk) {
      throw ApiException(
        message.isEmpty ? _fallbackError : message,
        code: errorCode,
      );
    }
    return data;
  }
}
