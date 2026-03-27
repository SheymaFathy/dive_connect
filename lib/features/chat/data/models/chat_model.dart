import 'package:dive_connect/features/auth/auth/models/user_model.dart';
import 'package:dive_connect/features/chat/data/models/message_model.dart';
class ChatModel {
  final String id;
  final String touristId;
  final String diverId;
  final String? adminId;

  // للعرض فقط
  UserModel? otherUser;
  MessageModel? lastMessage;

  ChatModel({
    required this.id,
    required this.touristId,
    required this.diverId,
    this.adminId,
    this.otherUser,
    this.lastMessage,
  });

  /// Support/Admin chat: أحد الطرفين فقط موجود (الآخر null)
  bool get isSupportChat => touristId.isEmpty || diverId.isEmpty;

  bool get isAdminChat => adminId != null && adminId!.isNotEmpty;

  bool get isSupportOrAdmin => isSupportChat || isAdminChat;

  factory ChatModel.fromJson(Map<String, dynamic> json) {
    return ChatModel(
      id: json['id']?.toString() ?? '',
      touristId: json['tourist_id']?.toString() ?? '',
      diverId: json['diver_id']?.toString() ?? '',
      adminId: json['admin_id']?.toString(),
      otherUser: json['other_user'] != null
          ? UserModel.fromJson(json['other_user'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tourist_id': touristId,
      'diver_id': diverId,
      'admin_id': adminId,
      if (otherUser != null) 'other_user': otherUser!.toJson(),
    };
  }
}

