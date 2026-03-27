import 'package:dive_connect/core/di/dependancy_injection.dart';
import 'package:dive_connect/core/utilies/styles/app_text_styles.dart';
import 'package:dive_connect/features/chat/data/models/message_model.dart';
import 'package:dive_connect/features/chat/views/widgets/message_bubble.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Chat Timeline حقيقي مثل WhatsApp
/// - لا grouping حسب المرسل - messages[index] مباشرة
/// - التمييز: isMe = senderId == currentUserId (وليس senderRole)
/// - لا reverse مرتين - لا إعادة ترتيب أثناء build
class MessagesListView extends StatefulWidget {
  const MessagesListView({
    super.key,
    required this.messages,
    this.otherParticipantName = 'دعم العملاء',
  });

  final List<MessageModel> messages;
  final String otherParticipantName;

  @override
  State<MessagesListView> createState() => _MessagesListViewState();
}

class _MessagesListViewState extends State<MessagesListView> {
  final _scrollController = ScrollController();

  @override
  void didUpdateWidget(MessagesListView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.messages.length != oldWidget.messages.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToLatest());
    }
  }

  void _scrollToLatest() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    if (dateTime.day == now.day &&
        dateTime.month == now.month &&
        dateTime.year == now.year) {
      return DateFormat('HH:mm').format(dateTime);
    }
    return DateFormat('dd/MM HH:mm').format(dateTime);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = getIt<SupabaseClient>().auth.currentUser!.id;
    final messages = widget.messages;

    return Expanded(
      child: ListView.builder(
        controller: _scrollController,
        itemCount: messages.length,
        itemBuilder: (context, index) {
          final message = messages[index];
          final isMe = message.senderUserId == currentUserId;
          final senderName = isMe ? 'أنت' : widget.otherParticipantName;
          final timeStr = _formatTime(message.createdAt);

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              crossAxisAlignment:
                  isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                MessageBubble(
                  isMe: isMe,
                  senderName: senderName,
                  message: message.message,
                ),
                const SizedBox(height: 2),
                Padding(
                  padding: EdgeInsets.only(
                    right: isMe ? 8 : 0,
                    left: isMe ? 0 : 8,
                  ),
                  child: Text(
                    timeStr,
                    style: AppTextStyles.title12White500.copyWith(
                      color: Colors.white54,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
