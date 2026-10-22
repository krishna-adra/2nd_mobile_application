import 'dart:async';

import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../../../json/professional/tour_json.dart';
import '../../../services/common/notification_permission_service.dart';
import '../../../store/common/role_store.dart';
import '../../../store/common/session_store.dart';
import '../../../store/common/user_store.dart';
import '../../../store/professional/notification_permission_store.dart';
import '../../../store/professional/tour_store.dart';
import '../../../utils/flag_storage.dart';

/// The tour store follows the signed-in account (e-mail + role) and is rebuilt
/// on every sign-out, so one user's finished tours never hide another's.
ChangeNotifierProxyProvider3<SessionStore, UserStore, RoleStore, TourStore>
_tourStoreProvider(FlagStorage flags) {
  var epoch = -1;
  return ChangeNotifierProxyProvider3<
    SessionStore,
    UserStore,
    RoleStore,
    TourStore
  >(
    create: (context) {
      epoch = context.read<SessionStore>().epoch;
      return TourStore(flags);
    },
    update: (_, session, user, roles, previous) {
      var store = previous ?? TourStore(flags);
      if (session.epoch != epoch) {
        epoch = session.epoch;
        store = TourStore(flags);
      }
      final email = session.session?.email ?? user.summary?.email;
      unawaited(
        store.bindAccount(tourAccountId(email: email, role: roles.role)),
      );
      return store;
    },
  );
}

/// Providers for what the signed-in shell owns: the guided-tour flags and the
/// device's notification permission.
List<SingleChildWidget> shellProviders(TourJson tourData) {
  const flags = FlagStorage();
  return [
    Provider<TourJson>.value(value: tourData),
    _tourStoreProvider(flags),
    ChangeNotifierProvider(
      create: (_) =>
          NotificationPermissionStore(
              const NotificationPermissionService(),
              flags,
            )
            ..watchLifecycle()
            ..refresh(),
    ),
  ];
}
