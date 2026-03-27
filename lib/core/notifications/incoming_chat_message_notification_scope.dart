import 'dart:async';

import 'package:dive_connect/core/di/dependancy_injection.dart';
import 'package:dive_connect/core/notifications/chat_foreground_tracker.dart';
import 'package:dive_connect/core/notifications/local_notifications_services.dart';
import 'package:dive_connect/core/notifications/notification_dedupe.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// يستمع لإدراج صفوف في [messages] لمحادثات المستخدم ويعرض إشعاراً محلياً
/// (بدون الاعتماد على FCM أو Edge Functions).
///
/// يجب تفعيل Realtime لجدولي `messages` و`chat_participants` في لوحة Supabase
/// (Database → Publications أو Realtime).
class IncomingChatMessageNotificationScope extends StatefulWidget {
  const IncomingChatMessageNotificationScope({super.key, required this.child});

  final Widget child;

  @override
  State<IncomingChatMessageNotificationScope> createState() =>
      _IncomingChatMessageNotificationScopeState();
}

class _IncomingChatMessageNotificationScopeState
    extends State<IncomingChatMessageNotificationScope> {
  RealtimeChannel? _messagesChannel;
  RealtimeChannel? _participantsChannel;
  StreamSubscription<AuthState>? _authSub;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _authSub = getIt<SupabaseClient>().auth.onAuthStateChange.listen((_) {
      _scheduleRestart();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _scheduleRestart());
  }

  void _scheduleRestart() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (mounted) _restart();
    });
  }

  Future<void> _restart() async {
    await _unsubscribe();
    final uid = getIt<SupabaseClient>().auth.currentUser?.id;
    if (uid == null) return;
    await _start(uid);
  }

  Future<void> _unsubscribe() async {
    if (_messagesChannel != null) {
      await _messagesChannel!.unsubscribe();
      _messagesChannel = null;
    }
    if (_participantsChannel != null) {
      await _participantsChannel!.unsubscribe();
      _participantsChannel = null;
    }
  }

  Future<List<String>> _loadChatIds(String uid) async {
    final res = await getIt<SupabaseClient>()
        .from('chat_participants')
        .select('chat_id')
        .eq('user_id', uid);
    final rows = List<Map<String, dynamic>>.from(res as List);
    return rows
        .map((e) => e['chat_id']?.toString())
        .whereType<String>()
        .toList();
  }

  Future<void> _start(String uid) async {
    final client = getIt<SupabaseClient>();

    _participantsChannel = client
        .channel('incoming-msg-participants-$uid')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'chat_participants',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: uid,
          ),
          callback: (_) => _scheduleRestart(),
        )
        .subscribe();

    final chatIds = await _loadChatIds(uid);
    if (chatIds.isEmpty) return;

    _messagesChannel = client
        .channel('incoming-msg-messages-$uid')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'messages',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.inFilter,
            column: 'chat_id',
            value: chatIds,
          ),
          callback: (payload) => _onNewMessage(uid, payload),
        )
        .subscribe();
  }

  Future<void> _onNewMessage(String uid, PostgresChangePayload payload) async {
    final rec = payload.newRecord;
    final senderId =
        (rec['sender_user_id'] ?? rec['sender_id'])?.toString() ?? '';
    if (senderId == uid) return;

    final chatId = rec['chat_id']?.toString() ?? '';
    if (chatId.isNotEmpty && ChatForegroundTracker.isViewingChat(chatId)) {
      return;
    }

    final messageId = rec['id']?.toString() ?? '';
    if (!NotificationDedupe.consumeIfNew(messageId)) return;

    final text = rec['message']?.toString() ?? '';
    final preview = text.length > 160 ? '${text.substring(0, 160)}…' : text;

    await LocalNotificationsServices.showBasicNotification(
      id: DateTime.now().millisecondsSinceEpoch % 2147483647,
      title: 'رسالة جديدة',
      body: preview.isEmpty ? ' ' : preview,
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _authSub?.cancel();
    unawaited(_unsubscribe());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
