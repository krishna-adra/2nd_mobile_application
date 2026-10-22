import 'package:provider/single_child_widget.dart';

import '../../../services/api/api_client.dart';
import '../../../services/employer/employer_pool_service.dart';
import '../../../store/employer/employer_pool_store.dart';
import '../../../store/employer/pool_candidate_store.dart';
import '../../common/session_scoped.dart';

/// Providers for Employer Pool (pool search, filters, profile, invite to apply). Add stores with `sessionScoped(...)`
/// so they are rebuilt on every sign-out; the registry in
/// `employer_provider_registry.dart` already spreads this list.
List<SingleChildWidget> employerPoolProviders(ApiClient api) {
  final service = EmployerPoolService(api);
  return [
    sessionScoped((_) => EmployerPoolStore(service)),
    sessionScoped((_) => PoolCandidateStore(service)),
  ];
}
