// features/chat/view_models/admin_chat_cubit/admin_chat_cubit.dart

import 'package:dive_connect/features/chat/data/models/chat_model.dart';
import 'package:dive_connect/features/chat/data/repositories/chat_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'admin_chat_state.dart';

/// Cubit للتعامل مع شات الدعم (Support Ticket)
/// يستخدم getOrCreateSupportChat من الريبو الجديد
class AdminChatCubit extends Cubit<AdminChatState> {
  AdminChatCubit({
    required this.repository,
    required this.userId,
    required this.userRole, // 'tourist' أو 'diver'
  }) : super(AdminChatInitial());

  final ChatRepository repository;
  final String userId;
  final String userRole;

  Future<void> getOrCreate() async {
    if (state is AdminChatLoading) return;
    emit(AdminChatLoading());

    try {
      final chat = await repository.getOrCreateSupportChat(role: userRole);
      emit(AdminChatReady(chat: chat));
    } catch (e) {
      final msg = e.toString().replaceFirst(RegExp(r'^Exception:\s*'), '');
      emit(AdminChatFailure(error: msg));
    }
  }
}