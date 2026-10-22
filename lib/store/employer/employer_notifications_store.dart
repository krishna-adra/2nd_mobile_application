import '../professional/notifications_store.dart';

/// The employer's notification list. The behaviour is the shared
/// [NotificationsStore]; this type exists so both roles can be provided side by
/// side. Created with a `NotificationsService` that points at
/// `EmployerEndpoints.notifications`.
class EmployerNotificationsStore extends NotificationsStore {
  EmployerNotificationsStore(super.service, {super.onUnreadChanged});
}
