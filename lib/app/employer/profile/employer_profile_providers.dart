import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../../../services/api/api_client.dart';
import '../../../services/employer/employer_profile_service.dart';
import '../../../store/common/user_store.dart';
import '../../../store/employer/employer_profile_store.dart';
import '../../common/session_scoped.dart';

/// Providers for Employer Profile (organisation profile and hiring team). Add stores with `sessionScoped(...)`
/// so they are rebuilt on every sign-out; the registry in
/// `employer_provider_registry.dart` already spreads this list.
List<SingleChildWidget> employerProfileProviders(ApiClient api) {
  final service = EmployerProfileService(api);
  return [
    sessionScoped(
      (context) => EmployerProfileStore(
        service,
        onPhotoChanged: () =>
            context.read<UserStore>().refresh(bustPhoto: true),
      ),
    ),
  ];
}
