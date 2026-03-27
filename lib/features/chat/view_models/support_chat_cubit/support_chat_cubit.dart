import 'package:dive_connect/features/chat/data/models/chat_model.dart';
import 'package:dive_connect/features/chat/data/repositories/chat_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'support_chat_state.dart';

/// Handles the "Contact Support" flow:
///   1. Look for an existing support chat in Supabase.
///   2. If none exists, create one.
///   3. Emit [SupportChatReady] with the [ChatModel] so the UI can navigate.
///
/// [role] must be either `'tourist'` or `'diver'`.
class SupportChatCubit extends Cubit<SupportChatState> {
  SupportChatCubit({
    required this.repository,
    required this.role,
  }) : super(SupportChatInitial());

  final ChatRepository repository;
  final String role;

  Future<void> getOrCreate() async {
    if (state is SupportChatLoading) return;
    emit(SupportChatLoading());
    try {
      final chat = await repository.getOrCreateSupportChat(role: role);
      emit(SupportChatReady(chat: chat));
    } catch (e) {
      emit(SupportChatFailure(error: e.toString()));
    }
  }
}
