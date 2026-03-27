import 'package:dive_connect/core/notifications/local_notifications_services.dart';
import 'package:dive_connect/core/notifications/notification_dedupe.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

/// يعرض رسالة FCM كإشعار محلي منبثق (مقدمة التطبيق أو بيانات فقط).
Future<void> displayRemoteMessageAsLocalNotification(RemoteMessage message) async {
  final dedupeKey =
      message.data['message_id']?.toString() ?? message.messageId ?? '';
  if (!NotificationDedupe.consumeIfNew(dedupeKey)) return;

  final title = message.notification?.title ??
      message.data['title'] ??
      'Dive Connect';
  final body = message.notification?.body ?? message.data['body'] ?? '';
  final combined = '$title$body'.trim();
  if (combined.isEmpty) return;

  final rawImage = message.data['imageUrl'] ?? message.data['image'];
  final imageUrl =
      rawImage is String && rawImage.isNotEmpty ? rawImage : null;

  final idBase = message.messageId != null
      ? message.messageId!.hashCode
      : (message.sentTime?.millisecondsSinceEpoch ??
          DateTime.now().millisecondsSinceEpoch);
  final safeId = idBase.abs() % 2147483647;

  await LocalNotificationsServices.showImageNotificationFromUrl(
    id: safeId,
    title: title,
    body: body.isEmpty ? ' ' : body,
    imageUrl: imageUrl,
  );
}
