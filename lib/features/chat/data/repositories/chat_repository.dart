import 'dart:async';

import 'package:dive_connect/features/auth/auth/models/user_model.dart';
import 'package:dive_connect/features/chat/data/models/chat_model.dart';
import 'package:dive_connect/features/chat/data/models/message_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

class ChatRepository {
  ChatRepository(this._supabase);

  final SupabaseClient _supabase;

  String get currentUserId => _supabase.auth.currentUser!.id;

  RealtimeChannel? _chatsChannel;

  //══════════════════════════════════════════
  // USER
  //══════════════════════════════════════════

  Future<UserModel> getUserById(String userId) async {
    final response = await _supabase
        .from('users')
        .select()
        .eq('id', userId)
        .limit(1)
        .maybeSingle();

    if (response == null) return UserModel.empty();
    return UserModel.fromJson(response);
  }

  //══════════════════════════════════════════
  // SUPPORT CHAT (Ticket System)
  //══════════════════════════════════════════

  /// يفضّل صفاً من [admin_presence]؛ إن لم يوجد يستخدم مستخدماً بدور `admin` في [users].
  Future<String?> _resolveSupportAdminUserId() async {
    try {
      final presence = await _supabase
          .from('admin_presence')
          .select()
          .limit(1)
          .maybeSingle();

      if (presence != null) {
        final raw =
            presence['admin_id'] ?? presence['user_id'] ?? presence['id'];
        final id = raw?.toString();
        if (id != null && id.isNotEmpty) return id;
      }
    } catch (_) {}

    try {
      final adminUser = await _supabase
          .from('users')
          .select('id')
          .or('role.eq.admin,role.eq.super_admin')
          .limit(1)
          .maybeSingle();

      final id = adminUser?['id']?.toString();
      if (id != null && id.isNotEmpty) return id;
    } catch (_) {}

    return null;
  }

  Future<ChatModel> getOrCreateSupportChat({required String role}) async {
    final userId = currentUserId;

    final mySupportChats = await _supabase
        .from('chat_participants')
        .select('chat_id')
        .eq('user_id', userId)
        .inFilter('role', ['tourist', 'diver']);

    final chatIds = (mySupportChats as List)
        .map((e) => e['chat_id']?.toString())
        .whereType<String>()
        .toList();

    if (chatIds.isNotEmpty) {
      for (final chatId in chatIds) {
        final participants = await _supabase
            .from('chat_participants')
            .select('role')
            .eq('chat_id', chatId);

        final roles = (participants as List)
            .map((p) => p['role']?.toString())
            .whereType<String>()
            .toList();
        final touristDiverCount =
            roles.where((r) => r == 'tourist' || r == 'diver').length;

        if (touristDiverCount == 1) {
          final chat = await _supabase
              .from('chats')
              .select()
              .eq('id', chatId)
              .maybeSingle();
          if (chat != null) return ChatModel.fromJson(chat);
        }
      }
    }

    final adminId = await _resolveSupportAdminUserId();
    if (adminId == null || adminId.isEmpty) {
      throw Exception('الدعم غير متاح حالياً');
    }

    final newChatId = const Uuid().v4();

    await _supabase.from('chats').insert({
      'id': newChatId,
      if (role == 'tourist') 'tourist_id': userId,
      if (role == 'diver') 'diver_id': userId,
    });

    await _supabase.from('chat_participants').insert({
      'chat_id': newChatId,
      'user_id': userId,
      'role': role,
    });

    await _supabase.from('chat_participants').insert({
      'chat_id': newChatId,
      'user_id': adminId,
      'role': 'admin',
    });

    return ChatModel.fromJson({'id': newChatId});
  }

  //══════════════════════════════════════════
  // TOURIST ↔ DIVER (محادثة مباشرة)
  //══════════════════════════════════════════

  /// يعيد محادثة موجودة بين السائح والغواص أو ينشئ صفاً جديداً في [chats] + [chat_participants].
  /// يُستدعى عند فتح الشاشة بـ `id` فارغ و`tourist_id` + `diver_id` (معرّفات [users]).
  Future<ChatModel> getOrCreateTouristDiverChat({
    required String touristUserId,
    required String diverUserId,
  }) async {
    if (touristUserId.isEmpty || diverUserId.isEmpty) {
      throw ArgumentError('touristUserId and diverUserId must not be empty');
    }

    final existing = await _supabase
        .from('chats')
        .select()
        .eq('tourist_id', touristUserId)
        .eq('diver_id', diverUserId)
        .maybeSingle();

    if (existing != null) {
      return ChatModel.fromJson(Map<String, dynamic>.from(existing));
    }

    final newChatId = const Uuid().v4();

    await _supabase.from('chats').insert({
      'id': newChatId,
      'tourist_id': touristUserId,
      'diver_id': diverUserId,
      'is_admin_chat': false,
    });

    await _supabase.from('chat_participants').insert([
      {
        'chat_id': newChatId,
        'user_id': touristUserId,
        'role': 'tourist',
      },
      {
        'chat_id': newChatId,
        'user_id': diverUserId,
        'role': 'diver',
      },
    ]);

    return ChatModel(
      id: newChatId,
      touristId: touristUserId,
      diverId: diverUserId,
    );
  }

  //══════════════════════════════════════════
  // STREAM MY CHATS
  //══════════════════════════════════════════

  Stream<List<ChatModel>> streamMyChats() async* {
    final controller = StreamController<List<ChatModel>>();

    Future<void> loadChats() async {
      final chats = await fetchMyChatsWithDetails();
      controller.add(chats);
    }

    // تحميل أولي
    await loadChats();

    // الاشتراك في Realtime
    _chatsChannel?.unsubscribe();

    _chatsChannel = _supabase.channel('public:messages');

    _chatsChannel!
        .onPostgresChanges(
      event: PostgresChangeEvent.insert,
      schema: 'public',
      table: 'messages',
      callback: (payload) async {
        await loadChats();
      },
    )
        .subscribe();

    yield* controller.stream;
  }

  //══════════════════════════════════════════
  // FETCH CHATS WITH LAST MESSAGE
  //══════════════════════════════════════════

  Future<List<ChatModel>> fetchMyChatsWithDetails() async {
    final userId = currentUserId;

    final participants = await _supabase
        .from('chat_participants')
        .select('chat_id')
        .eq('user_id', userId);

    if (participants.isEmpty) return [];

    final chatIds = (participants as List)
        .map((e) => e['chat_id']?.toString())
        .whereType<String>()
        .toList();

    final chatsResponse =
    await _supabase.from('chats').select().inFilter('id', chatIds);

    final chats =
    (chatsResponse as List).map((e) => ChatModel.fromJson(e)).toList();

    for (final chat in chats) {
      chat.lastMessage = await getLastMessage(chat.id);

      final users = await _supabase
          .from('chat_participants')
          .select('user_id')
          .eq('chat_id', chat.id);

      for (final u in users) {
        final otherUserId = u['user_id']?.toString();
        if (otherUserId != null && otherUserId != userId) {
          chat.otherUser = await getUserById(otherUserId);
          break;
        }
      }
    }

    // ترتيب قائمة الشات حسب آخر رسالة
    chats.sort((a, b) {
      final aTime = a.lastMessage?.createdAt ?? DateTime(1970);
      final bTime = b.lastMessage?.createdAt ?? DateTime(1970);
      return bTime.compareTo(aTime);
    });

    return chats;
  }

  //══════════════════════════════════════════
  // LAST MESSAGE
  //══════════════════════════════════════════

  Future<MessageModel?> getLastMessage(String chatId) async {
    final response = await _supabase
        .from('messages')
        .select()
        .eq('chat_id', chatId)
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();

    if (response == null) return null;

    return MessageModel.fromJson(response);
  }

  //══════════════════════════════════════════
  // FETCH MESSAGES (داخل صفحة الشات)
  //══════════════════════════════════════════

  /// تحويل payload من Realtime إلى MessageModel
  MessageModel parseMessageFromPayload(Map<String, dynamic> payload) {
    return MessageModel.fromJson(Map<String, dynamic>.from(payload));
  }

  Future<List<MessageModel>> fetchMessages(String chatId) async {
    final response = await _supabase
        .from('messages')
        .select()
        .eq('chat_id', chatId)
        .order('created_at', ascending: true);

    final list = (response as List)
        .map((e) => MessageModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    list.sort((a, b) {
      final byTime = a.createdAt.compareTo(b.createdAt);
      if (byTime != 0) return byTime;
      return a.id.compareTo(b.id);
    });
    return list;
  }

  //══════════════════════════════════════════
  // ACTIVE NOW (نشط الآن)
  //══════════════════════════════════════════

  /// Active users from my chats (last_seen within last 5 minutes)
  /// - Tourist: returns active divers
  /// - Diver: returns active tourists
  /// Returns Map: userId -> chatId for direct navigation
  Future<List<MapEntry<UserModel, String>>> fetchActiveNowUsers({required String role}) async {
    const activeThresholdMinutes = 5;
    final threshold = DateTime.now()
        .toUtc()
        .subtract(const Duration(minutes: activeThresholdMinutes))
        .toIso8601String();
    final userId = currentUserId;

    final participants = await _supabase
        .from('chat_participants')
        .select('chat_id')
        .eq('user_id', userId);

    if (participants.isEmpty) return [];

    final chatIds = (participants as List)
        .map((e) => e['chat_id']?.toString())
        .whereType<String>()
        .toList();

    final chats = await _supabase.from('chats').select().inFilter('id', chatIds);
    if (chats.isEmpty) return [];

    final otherUserIdToChatId = <String, String>{};
    for (final c in chats as List) {
      final chatId = c['id']?.toString() ?? '';
      final tid = c['tourist_id']?.toString();
      final did = c['diver_id']?.toString();
      if (role == 'tourist' && did != null && did.isNotEmpty) {
        otherUserIdToChatId[did] = chatId;
      }
      if (role == 'diver' && tid != null && tid.isNotEmpty) {
        otherUserIdToChatId[tid] = chatId;
      }
    }
    otherUserIdToChatId.remove(userId);
    if (otherUserIdToChatId.isEmpty) return [];

    final presence = await _supabase
        .from('user_presence')
        .select('user_id')
        .inFilter('user_id', otherUserIdToChatId.keys.toList())
        .gte('last_seen', threshold);

    final activeIds = (presence as List)
        .map((e) => e['user_id']?.toString())
        .whereType<String>()
        .toSet();

    if (activeIds.isEmpty) return [];

    final users = await _supabase
        .from('users')
        .select()
        .inFilter('id', activeIds.toList());

    final userList = (users as List)
        .map((e) => UserModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    return userList
        .map((u) => MapEntry(u, otherUserIdToChatId[u.id] ?? ''))
        .where((e) => e.value.isNotEmpty)
        .toList();
  }

  //══════════════════════════════════════════
  // SEND MESSAGE
  //══════════════════════════════════════════

  Future<MessageModel> sendMessage({
    required String chatId,
    required String message,
    required String senderRole,
  }) async {
    final response = await _supabase
        .from('messages')
        .insert({
      'chat_id': chatId,
      'sender_user_id': currentUserId,
      'sender_role': senderRole,
      'message': message,
    })
        .select()
        .single();

    return MessageModel.fromJson(response);
  }
}