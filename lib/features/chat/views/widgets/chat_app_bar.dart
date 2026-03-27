import 'package:dive_connect/core/utilies/colors/app_colors.dart';
import 'package:dive_connect/core/utilies/extensions/app_extensions.dart';
import 'package:dive_connect/core/utilies/styles/app_text_styles.dart';
import 'package:dive_connect/features/auth/auth/models/user_model.dart';
import 'package:dive_connect/features/chat/views/widgets/contact_admin_button.dart';
import 'package:flutter/material.dart';

class ChatAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ChatAppBar({
    super.key,
    required this.otherUser,
    required this.currentUserId,
    required this.senderRole,
  });

  final UserModel? otherUser;
  final String currentUserId;
  final String senderRole;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.thirdColor,
      foregroundColor: Colors.white,
      titleSpacing: 0,
      title: Row(
        children: [
          CircleAvatar(
            backgroundImage: NetworkImage(otherUser?.image ?? ''),
            radius: context.screenWidth * 0.05,
          ),
          SizedBox(width: context.screenWidth * 0.02),
          Flexible(
            child: Text(
              otherUser?.name ?? '',
              style: AppTextStyles.title20WhiteW500,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      actions: [
        ContactAdminAppBarAction(
          userId: currentUserId,
          userRole: senderRole,
        ),
        SizedBox(width: context.screenWidth * 0.02),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
