import 'package:provider/single_child_widget.dart';

import '../../../services/api/api_client.dart';
import '../../../services/employer/employer_home_service.dart';
import '../../../store/employer/employer_home_store.dart';
import '../../../store/employer/home_job_detail_store.dart';
import '../../common/session_scoped.dart';

/// Providers for Employer Home: the job post list with its actions, and the
/// job details page. Both are rebuilt on every sign-out.
List<SingleChildWidget> employerHomeProviders(ApiClient api) {
  final service = EmployerHomeService(api);
  return [
    sessionScoped((_) => EmployerHomeStore(service)),
    sessionScoped((_) => HomeJobDetailStore(service)),
  ];
}
