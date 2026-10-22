import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../../../json/common/auth_json.dart';
import '../../../services/api/api_client.dart';
import '../../../services/professional/profile_overlay_service.dart';
import '../../../store/professional/profile_overlay_store.dart';
import '../../../utils/flag_storage.dart';
import '../../common/session_scoped.dart';

/// Providers for the Home first-visit overlay: the static auth options it
/// shows and its store, rebuilt on every sign-out.
List<SingleChildWidget> homeProviders(ApiClient api, AuthJson authData) => [
  Provider<AuthJson>.value(value: authData),
  sessionScoped(
    (_) => ProfileOverlayStore(
      ProfileOverlayService(api, authData),
      const FlagStorage(),
    ),
  ),
];
