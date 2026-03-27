/// يمنع تكرار الإشعار لنفس الرسالة (مثلاً Realtime + FCM معاً).
class NotificationDedupe {
  static final Set<String> _ids = <String>{};

  /// يعيد false إذا كانت الرسالة أُشعِرت بها للتو.
  static bool consumeIfNew(String? messageId) {
    final id = messageId?.trim() ?? '';
    if (id.isEmpty) return true;
    if (_ids.contains(id)) return false;
    _ids.add(id);
    Future<void>.delayed(const Duration(seconds: 5), () => _ids.remove(id));
    return true;
  }
}
