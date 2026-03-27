part of 'chat_cubit.dart';


sealed class ChatState {}

final class ChatInitial extends ChatState {}

final class ChatLoading extends ChatState {}

final class ChatLoaded extends ChatState {
  final List<MessageModel> messages;
  ChatLoaded({required this.messages});
}

final class ChatFailure extends ChatState {
  final String error;
  ChatFailure({required this.error});
}
