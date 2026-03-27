// features/chat/view_models/admin_chat_cubit/admin_chat_state.dart

part of 'admin_chat_cubit.dart';

sealed class AdminChatState {}

final class AdminChatInitial extends AdminChatState {}

final class AdminChatLoading extends AdminChatState {}

final class AdminChatReady extends AdminChatState {
  final ChatModel chat;
  AdminChatReady({required this.chat});
}

final class AdminChatFailure extends AdminChatState {
  final String error;
  AdminChatFailure({required this.error});
}