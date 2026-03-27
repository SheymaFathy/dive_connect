// features/chat/views/widgets/contact_admin_button.dart

import 'package:dive_connect/core/app_route/route_names.dart';
import 'package:dive_connect/core/di/dependancy_injection.dart';
import 'package:dive_connect/features/chat/data/repositories/chat_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../view_models/chat_cubit/admin_chat_cubit.dart';

void _listenAdminChatState(
    BuildContext context,
    AdminChatState state,
    String userRole,
    ) {
  if (state is AdminChatReady) {
    Navigator.pushNamed(
      context,
      RouteNames.chatScreen,
      arguments: {
        ...state.chat.toJson(),
        'sender_role': userRole,
      },
    );
  } else if (state is AdminChatFailure) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(state.error),
        backgroundColor: Colors.red,
      ),
    );
  }
}

/// زر للشات مع Admin (للمستخدمين العاديين)
class ContactAdminButton extends StatelessWidget {
  const ContactAdminButton({
    super.key,
    required this.userId,
    required this.userRole, // 'tourist' أو 'diver'
  });

  final String userId;
  final String userRole;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AdminChatCubit(
        repository: getIt<ChatRepository>(),
        userId: userId,
        userRole: userRole,
      ),
      child: BlocConsumer<AdminChatCubit, AdminChatState>(
        listener: (ctx, state) => _listenAdminChatState(ctx, state, userRole),
        builder: (context, state) {
          final isLoading = state is AdminChatLoading;
          return ElevatedButton.icon(
            onPressed: isLoading
                ? null
                : () => context.read<AdminChatCubit>().getOrCreate(),
            icon: isLoading
                ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
                : const Icon(Icons.admin_panel_settings_outlined),
            label: const Text('مراسلة الإدارة'),
          );
        },
      ),
    );
  }
}

/// أيقونة في شريط التطبيق — مراسلة الإدارة (بدل الاتصال/الكاميرا)
class ContactAdminAppBarAction extends StatelessWidget {
  const ContactAdminAppBarAction({
    super.key,
    required this.userId,
    required this.userRole,
  });

  final String userId;
  final String userRole;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AdminChatCubit(
        repository: getIt<ChatRepository>(),
        userId: userId,
        userRole: userRole,
      ),
      child: BlocConsumer<AdminChatCubit, AdminChatState>(
        listener: (ctx, state) => _listenAdminChatState(ctx, state, userRole),
        builder: (context, state) {
          final isLoading = state is AdminChatLoading;
          return IconButton(
            tooltip: 'مراسلة الإدارة',
            icon: isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.admin_panel_settings_outlined),
            onPressed:
                isLoading ? null : () => context.read<AdminChatCubit>().getOrCreate(),
          );
        },
      ),
    );
  }
}