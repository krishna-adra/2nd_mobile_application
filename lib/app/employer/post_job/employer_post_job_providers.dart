import 'package:provider/single_child_widget.dart';

import '../../../services/api/api_client.dart';
import '../../../services/employer/post_job_service.dart';
import '../../../store/employer/post_job_store.dart';
import '../../../store/employer/post_listings_store.dart';
import '../../common/session_scoped.dart';

/// Providers for the post-a-job wizard: the wizard itself and the saved
/// drafts and past jobs it can start from. Both are rebuilt on sign-out.
List<SingleChildWidget> employerPostJobProviders(ApiClient api) {
  final service = PostJobService(api);
  return [
    sessionScoped((_) => PostJobStore(service)),
    sessionScoped((_) => PostListingsStore(service)),
  ];
}
