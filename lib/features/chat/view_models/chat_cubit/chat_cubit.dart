import 'package:dive_connect/features/chat/data/models/message_model.dart';
import 'package:dive_connect/features/chat/data/repositories/chat_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'chat_state.dart';

class ChatCubit extends Cubit<ChatState> {
  ChatCubit({
    this.touristId = '',
    this.diverId = '',
    required this.senderRole,
    required this.repository,
    String? chatId,
  })  : _chatId = chatId,
        super(ChatLoading()) {
    _init();
  }

  final String touristId;
  final String diverId;
  final String senderRole;
  final ChatRepository repository;

  final String? _chatId;
  RealtimeChannel? _channel;

  /// القائمة الوحيدة للرسائل داخل التطبيق
  List<MessageModel> _messages = [];

  //══════════════════════════════════════════
  // INIT
  //══════════════════════════════════════════
  Future<void> _init() async {
    try {
      if (_chatId == null || _chatId.isEmpty) {
        emit(ChatFailure(error: 'Chat not initialized'));
        return;
      }

      await _loadInitialMessages();
      _subscribeRealtime();
    } catch (e) {
      emit(ChatFailure(error: e.toString()));
    }
  }

  //══════════════════════════════════════════
  // LOAD INITIAL MESSAGES
  //══════════════════════════════════════════
  Future<void> _loadInitialMessages() async {
    _messages = await repository.fetchMessages(_chatId!);
    _sortByCreatedAtOnly();
    emit(ChatLoaded(messages: List.from(_messages)));
  }

  /// ترتيب زمني فقط حسب created_at (لا senderRole ولا senderId ولا insertion order)
  void _sortByCreatedAtOnly() {
    _messages.sort((a, b) {
      final byTime = a.createdAt.compareTo(b.createdAt);
      if (byTime != 0) return byTime;
      return a.id.compareTo(b.id);
    });
  }

  //══════════════════════════════════════════
  // REALTIME
  //══════════════════════════════════════════
  void _subscribeRealtime() {
    final supabase = Supabase.instance.client;

    _channel = supabase
        .channel('chat-$_chatId')
        .onPostgresChanges(
      event: PostgresChangeEvent.insert,
      schema: 'public',
      table: 'messages',
      filter: PostgresChangeFilter(
        type: PostgresChangeFilterType.eq,
        column: 'chat_id',
        value: _chatId!,
      ),
      callback: (payload) {
        final newMessage = repository.parseMessageFromPayload(
          Map<String, dynamic>.from(payload.newRecord),
        );

        _messages.add(newMessage);
        _sortByCreatedAtOnly();
        emit(ChatLoaded(messages: List.from(_messages)));
      },
    )
        .subscribe();
  }
  //══════════════════════════════════════════
  // SEND MESSAGE
  //══════════════════════════════════════════
  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _chatId == null) return;

    await repository.sendMessage(
      chatId: _chatId,
      message: trimmed,
      senderRole: senderRole,
    );
  }

  @override
  Future<void> close() async {
    if (_channel != null) {
      await Supabase.instance.client.removeChannel(_channel!);
    }
    return super.close();
  }
}