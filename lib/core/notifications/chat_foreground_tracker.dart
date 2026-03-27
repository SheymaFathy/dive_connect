/// يمنع إشعار "رسالة جديدة" بينما المستخدم يفتح نفس المحادثة.
class ChatForegroundTracker {
  static String? _activeChatId;

  static void setActiveChatId(String? chatId) {
    _activeChatId = (chatId != null && chatId.isNotEmpty) ? chatId : null;
  }

  static void clear() => _activeChatId = null;

  static bool isViewingChat(String chatId) =>
      _activeChatId != null && _activeChatId == chatId;
}
