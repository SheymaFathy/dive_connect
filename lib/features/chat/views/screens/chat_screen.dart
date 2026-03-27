// features/chat/views/chat_screen.dart

import 'package:dive_connect/core/di/dependancy_injection.dart';
import 'package:dive_connect/core/notifications/chat_foreground_tracker.dart';
import 'package:dive_connect/features/chat/data/models/chat_model.dart';
import 'package:dive_connect/features/chat/data/repositories/chat_repository.dart';
import 'package:dive_connect/features/chat/view_models/chat_cubit/chat_cubit.dart';
import 'package:dive_connect/features/chat/views/widgets/chat_app_bar.dart';
import 'package:dive_connect/features/chat/views/widgets/chat_screen_body.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  ChatModel? _chat;
  String _senderRole = 'tourist';
  Object? _error;
  bool _loading = true;
  bool _resolveStarted = false;

  @override
  void dispose() {
    ChatForegroundTracker.clear();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_resolveStarted) {
      _resolveStarted = true;
      _resolveChat();
    }
  }

  Future<void> _resolveChat() async {
    final route = ModalRoute.of(context);
    if (route?.settings.arguments is! Map<String, dynamic>) {
      if (mounted) {
        setState(() {
          _error = 'Invalid chat arguments';
          _loading = false;
        });
      }
      return;
    }

    final args = route!.settings.arguments as Map<String, dynamic>;
    _senderRole = args['sender_role'] as String? ?? 'tourist';
    var chatModel = ChatModel.fromJson(args);

    if (chatModel.id.isEmpty &&
        chatModel.touristId.isNotEmpty &&
        chatModel.diverId.isNotEmpty &&
        !chatModel.isSupportOrAdmin) {
      try {
        final resolved =
            await getIt<ChatRepository>().getOrCreateTouristDiverChat(
          touristUserId: chatModel.touristId,
          diverUserId: chatModel.diverId,
        );
        final preservedOtherUser = chatModel.otherUser;
        chatModel = ChatModel(
          id: resolved.id,
          touristId: resolved.touristId,
          diverId: resolved.diverId,
          adminId: resolved.adminId,
          otherUser: preservedOtherUser,
          lastMessage: resolved.lastMessage,
        );
      } catch (e) {
        if (mounted) {
          setState(() {
            _error = e;
            _loading = false;
          });
        }
        return;
      }
    }

    if (!mounted) return;
    setState(() {
      _chat = chatModel;
      _loading = false;
    });
    if (chatModel.id.isNotEmpty) {
      ChatForegroundTracker.setActiveChatId(chatModel.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('خطأ')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              _error.toString(),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final chatModel = _chat!;
    if (chatModel.id.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('محادثة')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'تعذّر تهيئة المحادثة: لا يوجد معرّف محادثة.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    return BlocProvider(
      create: (_) => ChatCubit(
        touristId: chatModel.touristId,
        diverId: chatModel.diverId,
        senderRole: _senderRole,
        repository: getIt<ChatRepository>(),
        chatId: chatModel.id,
      ),
      child: Scaffold(
        appBar: _buildAppBar(chatModel, _senderRole),
        body: ChatScreenBody(
          otherParticipantName: chatModel.isSupportOrAdmin
              ? 'دعم العملاء'
              : (chatModel.otherUser?.name ?? 'مستخدم'),
        ),
      ),
    );
  }

  PreferredSizeWidget? _buildAppBar(ChatModel chat, String role) {
    if (chat.isSupportChat) {
      return const _SupportChatAppBar();
    }
    if (chat.isAdminChat) {
      return const _AdminChatAppBar();
    }
    return ChatAppBar(
      otherUser: chat.otherUser,
      currentUserId: getIt<ChatRepository>().currentUserId,
      senderRole: role,
    );
  }
}

class _SupportChatAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _SupportChatAppBar();

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Row(
        children: const [
          Icon(Icons.support_agent_outlined),
          SizedBox(width: 8),
          Text('دعم العملاء'),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _AdminChatAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _AdminChatAppBar();

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Row(
        children: const [
          Icon(Icons.admin_panel_settings_outlined),
          SizedBox(width: 8),
          Text('المسؤول'),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
