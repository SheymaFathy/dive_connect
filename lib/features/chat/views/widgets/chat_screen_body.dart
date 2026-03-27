import 'package:dive_connect/core/utilies/assets/images/app_images.dart';
import 'package:dive_connect/core/utilies/assets/lotties/app_lotties.dart';
import 'package:dive_connect/core/utilies/extensions/app_extensions.dart';
import 'package:dive_connect/features/chat/view_models/chat_cubit/chat_cubit.dart';
import 'package:dive_connect/features/chat/views/widgets/messages_list_view.dart';
import 'package:dive_connect/features/chat/views/widgets/send_message.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';

class ChatScreenBody extends StatefulWidget {
  const ChatScreenBody({super.key, this.otherParticipantName = 'دعم العملاء'});

  final String otherParticipantName;

  @override
  State<ChatScreenBody> createState() => _ChatScreenBodyState();
}

class _ChatScreenBodyState extends State<ChatScreenBody> {
  final TextEditingController _messageController = TextEditingController();

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _sendMessage(BuildContext context) {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;
    _messageController.clear();

    context.read<ChatCubit>().sendMessage(text).catchError((e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('فشل الإرسال: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(AppImages.homeBackgroundImage),
          fit: BoxFit.cover,
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        context.screenWidth * 0.04,
        context.screenHeight * 0.01,
        context.screenWidth * 0.04,
        0,
      ),
      child: BlocBuilder<ChatCubit, ChatState>(
        builder: (context, state) {
          return switch (state) {
            ChatInitial() || ChatLoading() =>
              Center(child: Lottie.asset(AppLotties.loadingLottie)),
            ChatFailure(:final error) => Center(child: Text(error)),
            ChatLoaded(:final messages) => Column(
                children: [
                  MessagesListView(
                    messages: messages,
                    otherParticipantName: widget.otherParticipantName,
                  ),
                  SafeArea(
                    top: false,
                    child: SendMessage(
                      controller: _messageController,
                      onSend: () => _sendMessage(context),
                    ),
                  ),
                ],
              ),
          };
        },
      ),
    );
  }
}
