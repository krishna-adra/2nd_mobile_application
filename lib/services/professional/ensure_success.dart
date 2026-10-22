import '../api/api_exception.dart';
import '../api/api_response.dart';

/// Codes the web treats as success for `/professional_updated_home`
/// (200 flags a first visit after resume parsing).
const int _kFirstVisitCode = 200;

/// Returns [res] when the backend reported success, otherwise throws an
/// [ApiException] carrying the server message or [fallback].
ApiResponse ensureSuccess(
  ApiResponse res,
  String fallback, {
  bool allowFirstVisit = false,
}) {
  final ok =
      res.isSuccess || (allowFirstVisit && res.errorCode == _kFirstVisitCode);
  if (ok) return res;
  throw ApiException(
    res.message.isEmpty ? fallback : res.message,
    code: res.errorCode,
  );
}
