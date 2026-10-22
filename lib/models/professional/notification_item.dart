import '../common/json_read.dart';

final RegExp _htmlTag = RegExp(r'<[^>]*>');
final RegExp _spaces = RegExp(r'\s+');

/// One row of `/professional_notifications`. The backend may send HTML
/// anchors in `msg`; [message] is the readable text.
class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.message,
    required this.relativeTime,
    required this.isUnread,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) =>
      NotificationItem(
        id: readString(json, 'id'),
        message: readString(
          json,
          'msg',
        ).replaceAll(_htmlTag, ' ').replaceAll(_spaces, ' ').trim(),
        relativeTime: readString(json, 'relative_time'),
        isUnread: readString(json, 'view_status') == 'N',
      );

  final String id;
  final String message;
  final String relativeTime;
  final bool isUnread;
}
