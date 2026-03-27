part of 'chats_list_cubit.dart';

sealed class ChatsListState {}

final class ChatsListLoading extends ChatsListState {}

final class ChatsListLoaded extends ChatsListState {
  final List<ChatModel> chats;
  ChatsListLoaded({required this.chats});
}

final class ChatsListEmpty extends ChatsListState {}

final class ChatsListFailure extends ChatsListState {
  final String message;
  ChatsListFailure({required this.message});
}
