part of 'active_now_cubit.dart';

sealed class ActiveNowState {}

final class ActiveNowLoading extends ActiveNowState {}

final class ActiveNowLoaded extends ActiveNowState {
  final List<MapEntry<UserModel, String>> items; // user -> chatId
  ActiveNowLoaded({required this.items});
}

final class ActiveNowEmpty extends ActiveNowState {}
