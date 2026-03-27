import 'package:dive_connect/core/di/dependancy_injection.dart';
import 'package:dive_connect/core/network/supabase/presence/user_presence_service.dart';
import 'package:dive_connect/core/utilies/assets/lotties/app_lotties.dart';
import 'package:dive_connect/core/utilies/extensions/app_extensions.dart';
import 'package:dive_connect/core/utilies/styles/app_text_styles.dart';
import 'package:dive_connect/features/chat/data/repositories/chat_repository.dart';
import 'package:dive_connect/features/chat/view_models/chats_list_cubit/chats_list_cubit.dart';
import 'package:dive_connect/features/chat/views/widgets/chat_list_tile.dart';
import 'package:dive_connect/features/tourist/home/views/widgets/custom_background.dart';
import 'package:dive_connect/features/tourist/my_chats/views/widgets/active_now_list_view.dart';
import 'package:dive_connect/features/tourist/my_chats/views/widgets/messages_search_bar.dart';
import 'package:dive_connect/generated/locale_keys.g.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';

class MyChatsScreenBody extends StatefulWidget {
  const MyChatsScreenBody({super.key});

  @override
  State<MyChatsScreenBody> createState() => _MyChatsScreenBodyState();
}

class _MyChatsScreenBodyState extends State<MyChatsScreenBody> {
  @override
  void initState() {
    super.initState();
    updateUserPresence();
  }

  @override
  Widget build(BuildContext context) {
    return CustomBackground(
      child: BlocProvider(
        create: (_) => ChatsListCubit(
          repository: getIt<ChatRepository>(),
          role: 'tourist',
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: context.screenWidth * 0.03),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: context.screenHeight * 0.01),
              Center(
                child: Text(
                  LocaleKeys.messages.tr(),
                  style: AppTextStyles.title24WhiteExtraBold,
                ),
              ),
              SizedBox(height: context.screenHeight * 0.02),
              const MessagesSearchBar(),
              SizedBox(height: context.screenHeight * 0.02),
              Text(
                LocaleKeys.active_now.tr(),
                style: AppTextStyles.title20WhiteColorW700,
              ),
              SizedBox(height: context.screenHeight * 0.01),
              const ActiveNowListView(role: 'tourist'),
              SizedBox(height: context.screenHeight * 0.02),
              Text(
                LocaleKeys.messages.tr(),
                style: AppTextStyles.title20WhiteColorW700,
              ),
              SizedBox(height: context.screenHeight * 0.01),
              Expanded(
                child: BlocBuilder<ChatsListCubit, ChatsListState>(
                  builder: (context, state) {
                    return switch (state) {
                      ChatsListLoading() =>
                        Center(child: Lottie.asset(AppLotties.loadingLottie)),
                      ChatsListFailure(:final message) =>
                        Center(child: Text(message)),
                      ChatsListEmpty() => Center(
                          child: Lottie.asset(AppLotties.noRequestsLottie),
                        ),
                      ChatsListLoaded(:final chats) => ListView.builder(
                          padding: EdgeInsets.zero,
                          itemCount: chats.length,
                          itemBuilder: (context, index) => ChatListTile(
                            chat: chats[index],
                            senderRole: 'tourist',
                          ),
                        ),
                    };
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

