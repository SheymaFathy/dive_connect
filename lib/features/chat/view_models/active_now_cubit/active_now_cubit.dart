import 'package:dive_connect/core/network/supabase/presence/user_presence_service.dart';
import 'package:dive_connect/features/auth/auth/models/user_model.dart';
import 'package:dive_connect/features/chat/data/repositories/chat_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'active_now_state.dart';

class ActiveNowCubit extends Cubit<ActiveNowState> {
  ActiveNowCubit({
    required ChatRepository repository,
    required this.role,
  })  : _repository = repository,
        super(ActiveNowLoading()) {
    load();
  }

  final ChatRepository _repository;
  final String role; // 'tourist' | 'diver'

  Future<void> load() async {
    emit(ActiveNowLoading());
    await updateUserPresence();
    try {
      final items = await _repository.fetchActiveNowUsers(role: role);
      if (items.isEmpty) {
        emit(ActiveNowEmpty());
      } else {
        emit(ActiveNowLoaded(items: items));
      }
    } catch (_) {
      emit(ActiveNowEmpty());
    }
  }
}
