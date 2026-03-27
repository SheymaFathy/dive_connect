part of 'support_chat_cubit.dart';

@immutable
sealed class SupportChatState {}

final class SupportChatInitial extends SupportChatState {}

final class SupportChatLoading extends SupportChatState {}

final class SupportChatReady extends SupportChatState {
  final ChatModel chat;
  SupportChatReady({required this.chat});
}

final class SupportChatFailure extends SupportChatState {
  final String error;
  SupportChatFailure({required this.error});
}
