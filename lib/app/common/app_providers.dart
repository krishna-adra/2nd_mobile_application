import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../../json/common/auth_json.dart';
import '../../json/professional/tour_json.dart';
import '../../services/api/api_client.dart';
import '../../services/auth/auth_service.dart';
import '../../services/professional/sil_service.dart';
import '../../services/professional/user_service.dart';
import '../../models/common/user_role.dart';
import '../../store/common/nav_store.dart';
import '../../store/common/role_store.dart';
import '../../store/common/session_store.dart';
import '../../store/common/signup_store.dart';
import '../../store/common/user_store.dart';
import '../../utils/role_storage.dart';
import '../../utils/token_storage.dart';
import '../employer/employer_provider_registry.dart';
import '../professional/agents/agents_providers.dart';
import '../professional/home/home_providers.dart';
import '../professional/jobs/jobs_providers.dart';
import '../professional/learn/learn_providers.dart';
import '../professional/profile/profile_providers.dart';
import '../professional/shell/shell_providers.dart';

/// Every provider the app needs, assembled once in `main`. Each feature owns
/// its own list (`jobsProviders`, ...) so features do not edit one shared file;
/// the employer side does the same through `employerProviders`.
List<SingleChildWidget> buildAppProviders({
  required ApiClient api,
  required TokenStorage tokens,
  required AuthJson authData,
  required TourJson tourData,
  required bool hasToken,
  UserRole role = UserRole.professional,
  RoleStorage roleStorage = const RoleStorage(),
}) {
  final auth = AuthService(api, tokens);
  final roles = RoleStore(roleStorage, api, initial: role);
  final sil = SilService.withTokens(api, tokens);
  return [
    Provider<ApiClient>.value(value: api),
    ChangeNotifierProvider<RoleStore>.value(value: roles),
    ChangeNotifierProvider(
      create: (_) => SessionStore(
        auth,
        tokens,
        roles,
        hasToken: hasToken,
        onProfessionalSignOut: (token) =>
            sil.sendSessionEnd(silReasonLogout, token: token),
      ),
    ),
    ChangeNotifierProvider(
      create: (_) => SignupStore(auth, authData.professionalSteps),
    ),
    ChangeNotifierProvider(create: (_) => UserStore(UserService(api))),
    ChangeNotifierProvider(create: (_) => NavStore()),
    ...jobsProviders(api, sil),
    ...learnProviders(api),
    ...agentsProviders(api),
    ...homeProviders(api, authData),
    ...shellProviders(tourData),
    ...profileProviders(api),
    ...employerProviders(api),
  ];
}
