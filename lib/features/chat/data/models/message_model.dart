class MessageModel {
  final String id;
  final String chatId;
  final String senderUserId;
  final String senderRole;
  final String message;
  final DateTime createdAt;

  const MessageModel({
    required this.id,
    required this.chatId,
    required this.senderUserId,
    required this.senderRole,
    required this.message,
    required this.createdAt,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    final raw = Map<String, dynamic>.from(json);

    final createdAtRaw = raw['created_at'];
    if (createdAtRaw == null || createdAtRaw.toString().trim().isEmpty) {
      throw FormatException('Message must have created_at from database');
    }
    final createdAt = DateTime.parse(createdAtRaw.toString()).toLocal();

    return MessageModel(
      id: raw['id']?.toString() ?? '',
      chatId: raw['chat_id']?.toString() ?? '',
      senderUserId: (raw['sender_user_id'] ?? raw['sender_id'])?.toString() ?? '',
      senderRole: raw['sender_role']?.toString() ?? '',
      message: raw['message']?.toString() ?? '',
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toInsertJson() {
    return {
      'chat_id': chatId,
      'sender_user_id': senderUserId,
      'sender_role': senderRole,
      'message': message,
    };
  }
}