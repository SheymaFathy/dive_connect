import 'package:dive_connect/core/app_route/route_names.dart';
import 'package:dive_connect/core/utilies/extensions/app_extensions.dart';
import 'package:dive_connect/features/auth/auth/models/user_model.dart';
import 'package:flutter/material.dart';

class ActiveNowItem extends StatelessWidget {
  const ActiveNowItem({
    super.key,
    required this.user,
    required this.chatId,
    required this.senderRole,
    required this.currentUserId,
  });

  final UserModel user;
  final String chatId;
  final String senderRole; // 'tourist' | 'diver'
  final String currentUserId;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        right: context.screenWidth * 0.02,
      ),
      child: GestureDetector(
        onTap: () => context.pushNamed(
          RouteNames.chatScreen,
          arguments: {
            'id': chatId,
            'tourist_id': senderRole == 'tourist' ? currentUserId : user.id,
            'diver_id': senderRole == 'diver' ? currentUserId : user.id,
            'admin_id': null,
            'sender_role': senderRole,
            'other_user': user.toJson(),
          },
        ),
        child: Stack(
          children: [
            CircleAvatar(
              radius: context.screenWidth * 0.08,
              backgroundImage: user.image.isNotEmpty
                  ? NetworkImage(user.image)
                  : null,
              child: user.image.isEmpty ? const Icon(Icons.person) : null,
            ),
            Positioned(
              top: 0,
              right: 5,
              child: Icon(
                Icons.circle,
                color: Colors.green,
                size: context.screenWidth * 0.04,
              ),
            )
          ],
        ),
      ),
    );
  }
}
