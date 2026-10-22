import '../../models/professional/help_video.dart';
import '../api/api_client.dart';
import '../api/api_endpoints.dart';
import '../api/api_exception.dart';

import 'learning_response.dart';

/// Help videos (web: `handle_get_help_videos`).
class HelpService {
  HelpService(this._api);

  final ApiClient _api;

  Future<List<HelpVideo>> fetchVideos() async {
    final res = await _api.get(ApiEndpoints.helpVideosDetails);
    if (!res.isOk) {
      throw ApiException(
        res.message.isEmpty ? 'Could not load help videos' : res.message,
        code: res.errorCode,
      );
    }
    return (res.data as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(HelpVideo.fromJson)
        .toList();
  }
}
