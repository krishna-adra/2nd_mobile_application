import '../../models/common/user_summary.dart';
import '../api/api_client.dart';
import '../api/api_endpoints.dart';
import '../api/api_exception.dart';

/// Signed-in user header data (web: `handle_get_user_details`).
class UserService {
  UserService(this._api);

  final ApiClient _api;

  Future<UserSummary> fetchSummary() async {
    final res = await _api.get(ApiEndpoints.userDashboardDetails);
    final data = res.data;
    if (!res.isSuccess || data is! Map<String, dynamic>) {
      throw ApiException(
        res.message.isEmpty ? 'Could not load your account' : res.message,
        code: res.errorCode,
      );
    }
    return UserSummary.fromJson(data);
  }
}
