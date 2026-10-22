import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'download_result.dart';

/// Download notifications. Replaced by a fake in tests.
abstract class DownloadNotifier {
  /// Called with the payload when the user taps a notification while the
  /// app is running.
  set onTap(void Function(String payload) handler);

  /// [percent] 0..100, or null while the size is unknown.
  Future<void> showProgress(int id, String name, {int? percent});

  Future<void> showComplete(int id, DownloadResult result);

  Future<void> showFailed(int id, String name);

  /// Payload of the notification that started the app, null otherwise.
  Future<String?> launchPayload();
}

const String _kChannelId = 'downloads';
const String _kChannelName = 'Downloads';
const String _kChannelDescription = 'Progress and results of file downloads';
const int _kMaxPercent = 100;
const String _kIcon = 'ic_stat_download';

/// `flutter_local_notifications` behind [DownloadNotifier]. The plugin starts
/// on the first notification, not at app start.
class LocalDownloadNotifier implements DownloadNotifier {
  LocalDownloadNotifier({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  void Function(String payload)? _onTap;
  Future<void>? _ready;

  @override
  set onTap(void Function(String payload) handler) => _onTap = handler;

  Future<void> _init() => _ready ??= _plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings(_kIcon),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    ),
    onDidReceiveNotificationResponse: _handleResponse,
  );

  void _handleResponse(NotificationResponse response) {
    final payload = response.payload;
    if (payload != null) _onTap?.call(payload);
  }

  static NotificationDetails _details({bool busy = false, int? percent}) =>
      NotificationDetails(
        android: AndroidNotificationDetails(
          _kChannelId,
          _kChannelName,
          channelDescription: _kChannelDescription,
          icon: _kIcon,
          showProgress: busy,
          indeterminate: busy && percent == null,
          maxProgress: _kMaxPercent,
          progress: percent ?? 0,
          ongoing: busy,
          onlyAlertOnce: true,
        ),
        iOS: const DarwinNotificationDetails(),
      );

  Future<void> _show(
    int id,
    String title,
    String body, {
    bool busy = false,
    int? percent,
    String? payload,
  }) async {
    await _init();
    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: _details(busy: busy, percent: percent),
      payload: payload,
    );
  }

  @override
  Future<void> showProgress(int id, String name, {int? percent}) => _show(
    id,
    'Preparing $name…',
    percent == null ? 'Please wait' : '$percent%',
    busy: true,
    percent: percent,
  );

  @override
  Future<void> showComplete(int id, DownloadResult result) =>
      _show(id, 'Download complete', result.name, payload: result.toPayload());

  @override
  Future<void> showFailed(int id, String name) =>
      _show(id, 'Download failed', 'Could not save $name. Please try again.');

  @override
  Future<String?> launchPayload() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details == null || !details.didNotificationLaunchApp) return null;
    return details.notificationResponse?.payload;
  }
}
