import '../../models/professional/home_data.dart';
import '../api/api_client.dart';
import '../api/api_endpoints.dart';
import 'ensure_success.dart';

const int _kFirstVisitCode = 200;

/// Home tab data (web: `handle_get_professional_home`).
class HomeService {
  HomeService(this._api);

  final ApiClient _api;

  Future<HomeData> fetchHome() async {
    final res = ensureSuccess(
      await _api.get(ApiEndpoints.professionalUpdatedHome),
      'Could not load home',
      allowFirstVisit: true,
    );
    final data = res.data;
    final first = data is List && data.isNotEmpty ? data.first : data;
    return HomeData.fromJson(
      first is Map<String, dynamic> ? first : const {},
      isFirstVisit: res.errorCode == _kFirstVisitCode,
    );
  }
}
