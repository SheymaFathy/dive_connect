import 'package:dive_connect/core/di/dependancy_injection.dart';
import 'package:dive_connect/core/utilies/extensions/app_extensions.dart';
import 'package:dive_connect/features/chat/data/repositories/chat_repository.dart';
import 'package:dive_connect/features/chat/view_models/active_now_cubit/active_now_cubit.dart';
import 'package:dive_connect/features/tourist/my_chats/views/widgets/active_now_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ActiveNowListView extends StatelessWidget {
  const ActiveNowListView({
    super.key,
    required this.role,
  });

  final String role; // 'tourist' | 'diver'

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ActiveNowCubit(
        repository: getIt<ChatRepository>(),
        role: role,
      ),
      child: BlocBuilder<ActiveNowCubit, ActiveNowState>(
        builder: (context, state) {
          if (state is ActiveNowLoading || state is ActiveNowEmpty) {
            return SizedBox(
              height: context.screenHeight * 0.08,
              child: const Center(child: SizedBox.shrink()),
            );
          }
          if (state is! ActiveNowLoaded) return const SizedBox.shrink();

          final items = state.items;
          final currentUserId = getIt<SupabaseClient>().auth.currentUser?.id ?? '';

          return SizedBox(
            height: context.screenHeight * 0.08,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              itemBuilder: (context, index) {
                final entry = items[index];
                return ActiveNowItem(
                  user: entry.key,
                  chatId: entry.value,
                  senderRole: role,
                  currentUserId: currentUserId,
                );
              },
            ),
          );
        },
      ),
    );
  }
}

