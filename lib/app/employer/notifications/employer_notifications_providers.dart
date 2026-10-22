import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../../../services/api/api_client.dart';
import '../../../services/api/employer_endpoints.dart';
import '../../../services/professional/notifications_service.dart';
import '../../../store/common/user_store.dart';
import '../../../store/employer/employer_notifications_store.dart';
import '../../common/session_scoped.dart';

/// The employer notification list; it keeps the header bell badge in step
/// through `UserStore.setNotificationCount`. The notifications screen calls
/// `load()` on open.
List<SingleChildWidget> employerNotificationsProviders(ApiClient api) => [
  sessionScoped(
    (context) => EmployerNotificationsStore(
      NotificationsService(api, listPath: EmployerEndpoints.notifications),
      onUnreadChanged: context.read<UserStore>().setNotificationCount,
    ),
  ),
];
