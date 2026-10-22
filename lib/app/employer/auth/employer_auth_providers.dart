import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../../../json/employer/employer_auth_json.dart';
import '../../../services/api/api_client.dart';
import '../../../services/employer/employer_signup_service.dart';
import '../../../store/employer/employer_signup_store.dart';
import '../../common/session_scoped.dart';

/// Providers for Employer Auth (employer signup steps (web: employer_signup)):
/// the signup store, rebuilt on every sign-out, and the static option lists.
List<SingleChildWidget> employerAuthProviders(ApiClient api) => [
  FutureProvider<EmployerAuthJson?>(
    create: (_) => EmployerAuthJson.load(),
    initialData: null,
  ),
  sessionScoped(
    (_) =>
        EmployerSignupStore(EmployerSignupService(api), kEmployerSignupSteps),
  ),
];
