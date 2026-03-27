import 'dart:async';

import 'package:dive_connect/features/chat/data/models/chat_model.dart';
import 'package:dive_connect/features/chat/data/repositories/chat_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'chats_list_state.dart';

/// ChatsListCubit: يعتمد على chat_participants و streamMyChats
/// لا يستخدم RealtimeChannel كـ StreamSubscription (كان يسبب الخطأ)
/// يستخدم Stream من Supabase فقط + RealtimeChannel مخزن بشكل صحيح
class ChatsListCubit extends Cubit<ChatsListState> {
  ChatsListCubit({
    required this.repository,
    required this.role,
  }) : super(ChatsListLoading()) {
    _startStreaming();
  }

  final ChatRepository repository;
  final String role;

  /// الاشتراك في stream المحادثات - النوع الصحيح StreamSubscription
  StreamSubscription<List<ChatModel>>? _chatsStreamSub;

  /// قناة Realtime للرسائل - نستمع لـ INSERT في messages
  /// عند وصول رسالة جديدة نحدّث آخر رسالة في القائمة
  /// نستخدم removeChannel عند الإغلاق
  RealtimeChannel? _messagesChannel;

  final SupabaseClient _supabase = Supabase.instance.client;

  // ========================= STREAMING =========================

  /// بدء الاستماع: streamMyChats + قناة الرسائل
  void _startStreaming() {
    _chatsStreamSub?.cancel();
    _messagesChannel?.unsubscribe();

    /// 1️⃣ الاشتراك في stream المحادثات (من chat_participants)
    /// يُحدّث عند: إضافة مشارك جديد، دخول الأدمن، إلخ
    _chatsStreamSub = repository.streamMyChats().listen(
      (chats) {
        if (chats.isEmpty) {
          emit(ChatsListEmpty());
        } else {
          emit(ChatsListLoaded(chats: chats));
        }
      },
      onError: (e) => emit(ChatsListFailure(message: e.toString())),
    );

    /// 2️⃣ الاشتراك في تغييرات الرسائل (INSERT + DELETE + UPDATE)
    /// عند إضافة/حذف/تعديل رسالة → تحديث القائمة فوراً
    /// (بدون الحاجة لـ reload أو refresh يدوي)
    _messagesChannel = _supabase.channel('chats-list-messages').onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'messages',
      callback: (_) => _refreshChatsList(),
    )..subscribe();
  }

  /// إعادة جلب القائمة عند أي تغيير في الرسائل (إضافة / حذف / تعديل)
  Future<void> _refreshChatsList() async {
    try {
      final chats = await repository.fetchMyChatsWithDetails();
      if (chats.isEmpty) {
        emit(ChatsListEmpty());
      } else {
        emit(ChatsListLoaded(chats: chats));
      }
    } catch (_) {}
  }

  @override
  Future<void> close() async {
    _chatsStreamSub?.cancel();
    if (_messagesChannel != null) {
      await _supabase.removeChannel(_messagesChannel!);
    }
    return super.close();
  }
}