import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../../../services/api/api_client.dart';
import '../../../services/professional/home_service.dart';
import '../../../services/professional/notifications_service.dart';
import '../../../services/professional/profile_service.dart';
import '../../../services/professional/resume_builder_service.dart';
import '../../../services/professional/resume_tailor_service.dart';
import '../../../store/professional/home_store.dart';
import '../../../store/professional/notifications_store.dart';
import '../../../store/professional/profile_resume_store.dart';
import '../../../store/professional/profile_store.dart';
import '../../../store/professional/tour_store.dart';
import '../../../store/common/user_store.dart';

/// A store that forgets its data when the signed-in user goes away.
ChangeNotifierProxyProvider<UserStore, T> _forgetOnSignOut<
  T extends ChangeNotifier
>({required T Function(BuildContext) create, required void Function(T) reset}) {
  var hadSummary = false;
  return ChangeNotifierProxyProvider<UserStore, T>(
    create: create,
    update: (_, user, store) {
      // Only a summary that disappears means sign-out; a summary that never
      // loaded (slow or failed call) must not wipe data that did load.
      if (user.summary != null) {
        hadSummary = true;
      } else if (hadSummary) {
        hadSummary = false;
        reset(store!);
      }
      return store!;
    },
  );
}

/// Providers for Home, Notifications and Profile. Each store forgets its data
/// when the signed-in user goes away (`UserStore.summary` becomes null), and
/// tells [UserStore] when its changes affect the header (unread badge,
/// profile percentage).
List<SingleChildWidget> profileProviders(ApiClient api) => [
  _forgetOnSignOut<HomeStore>(
    create: (context) => HomeStore(
      HomeService(api),
      onFirstVisit: () => context.read<TourStore>().markFirstVisit(),
    ),
    reset: (store) => store.reset(),
  ),
  _forgetOnSignOut<NotificationsStore>(
    create: (context) => NotificationsStore(
      NotificationsService(api),
      onUnreadChanged: context.read<UserStore>().setNotificationCount,
    ),
    reset: (store) => store.reset(),
  ),
  _forgetOnSignOut<ProfileStore>(
    create: (context) => ProfileStore(
      ProfileService(api),
      onChanged: () => context.read<UserStore>().refresh(bustPhoto: true),
    ),
    reset: (store) => store.reset(),
  ),
  _forgetOnSignOut<ProfileResumeStore>(
    create: (_) =>
        ProfileResumeStore(ResumeBuilderService(api), ResumeTailorService(api)),
    reset: (store) => store.reset(),
  ),
];
