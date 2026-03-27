// features/chat/views/widgets/chat_list_tile.dart

import 'package:dive_connect/core/app_route/route_names.dart';
import 'package:dive_connect/core/utilies/extensions/app_extensions.dart';
import 'package:dive_connect/core/utilies/styles/app_text_styles.dart';
import 'package:dive_connect/features/chat/data/models/chat_model.dart';
import 'package:dive_connect/generated/locale_keys.g.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class ChatListTile extends StatelessWidget {
  const ChatListTile({
    super.key,
    required this.chat,
    required this.senderRole,
  });

  final ChatModel chat;
  final String senderRole; // 'tourist', 'diver', أو 'admin'

  @override
  Widget build(BuildContext context) {
    final user = chat.otherUser;

    String title;
    IconData? leadingIcon;

    if (senderRole == 'admin' && user != null) {
      title = user.name;
      leadingIcon = null;
    } else if (chat.isSupportOrAdmin) {
      title = 'دعم العملاء';
      leadingIcon = Icons.support_agent_outlined;
    } else {
      title = user?.name ?? LocaleKeys.unknown.tr();
    }

    return Column(
      children: [
        ListTile(
          onTap: () => context.pushNamed(
            RouteNames.chatScreen,
            arguments: {
              'id': chat.id,
              'tourist_id': chat.touristId,
              'diver_id': chat.diverId,
              'admin_id': chat.adminId,
              'sender_role': senderRole,
            },
          ),
          contentPadding: EdgeInsets.zero,
          leading: CircleAvatar(
            radius: context.screenWidth * 0.08,
            backgroundImage: user != null ? NetworkImage(user.image) : null,
            child: leadingIcon != null ? Icon(leadingIcon) : null,
          ),
          title: Text(
            title,
            style: AppTextStyles.title18WhiteExtraBold,
          ),
          subtitle: Text(
            chat.lastMessage?.message ?? LocaleKeys.no_messages_yet.tr(),
            style: AppTextStyles.title16White,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: const Icon(CupertinoIcons.chat_bubble, color: Colors.white),
        ),
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: context.screenWidth * 0.3,
            vertical: context.screenHeight * 0.005,
          ),
          child: const Divider(color: Colors.white54),
        ),
      ],
    );
  }
}