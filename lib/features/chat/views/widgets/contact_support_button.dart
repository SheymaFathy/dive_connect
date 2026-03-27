import 'package:dive_connect/core/app_route/route_names.dart';
import 'package:dive_connect/core/di/dependancy_injection.dart';
import 'package:dive_connect/core/utilies/colors/app_colors.dart';
import 'package:dive_connect/features/chat/data/repositories/chat_repository.dart';
import 'package:dive_connect/features/chat/view_models/support_chat_cubit/support_chat_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Shared navigation helper
// ─────────────────────────────────────────────────────────────────────────────

void _listenSupportChatState(
  BuildContext context,
  SupportChatState state,
  String role,
) {
  if (state is SupportChatReady) {
    Navigator.pushNamed(
      context,
      RouteNames.chatScreen,
      arguments: {
        ...state.chat.toJson(),
        'sender_role': role,
      },
    );
  } else if (state is SupportChatFailure) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(state.error),
        backgroundColor: Colors.red,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ElevatedButton variant
// ─────────────────────────────────────────────────────────────────────────────

/// A self-contained elevated button that finds or creates a support chat and
/// navigates to [RouteNames.chatsListScreen]. Does not open chat details.
///
/// ```dart
/// ContactSupportButton(role: 'tourist')  // or 'diver'
/// ```
class ContactSupportButton extends StatelessWidget {
  const ContactSupportButton({super.key, required this.role});

  /// `'tourist'` or `'diver'` — must match the current user's role.
  final String role;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SupportChatCubit(
        repository: getIt<ChatRepository>(),
        role: role,
      ),
      child: BlocConsumer<SupportChatCubit, SupportChatState>(
        listener: (ctx, state) => _listenSupportChatState(ctx, state, role),
        builder: (context, state) {
          final isLoading = state is SupportChatLoading;
          return ElevatedButton.icon(
            onPressed: isLoading
                ? null
                : () => context.read<SupportChatCubit>().getOrCreate(),
            icon: isLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.support_agent_outlined),
            label: const Text('مراسلة الإدارة'),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// IconButton variant (للشريط الجانبي - بجانب البحث)
// ─────────────────────────────────────────────────────────────────────────────

/// أيقونة مراسلة الإدارة - بجانب البحث مع خلفية مميزة
class ContactSupportIconButton extends StatelessWidget {
  const ContactSupportIconButton({super.key, required this.role, this.size});

  final String role;
  final double? size;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SupportChatCubit(
        repository: getIt<ChatRepository>(),
        role: role,
      ),
      child: BlocConsumer<SupportChatCubit, SupportChatState>(
        listener: (ctx, state) => _listenSupportChatState(ctx, state, role),
        builder: (context, state) {
          final isLoading = state is SupportChatLoading;
          return Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: isLoading
                  ? null
                  : () => context.read<SupportChatCubit>().getOrCreate(),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.thirdColor,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Icon(
                        Icons.support_agent_outlined,
                        size: size ?? 24,
                        color: Colors.white,
                      ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// FloatingActionButton variant
// ─────────────────────────────────────────────────────────────────────────────

/// زر عائم: أيقونة فقط (بدون نص)، في الطرف
class ContactSupportFab extends StatelessWidget {
  const ContactSupportFab({super.key, required this.role});

  /// `'tourist'` or `'diver'` — must match the current user's role.
  final String role;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SupportChatCubit(
        repository: getIt<ChatRepository>(),
        role: role,
      ),
      child: BlocConsumer<SupportChatCubit, SupportChatState>(
        listener: (ctx, state) => _listenSupportChatState(ctx, state, role),
        builder: (context, state) {
          final isLoading = state is SupportChatLoading;
          return FloatingActionButton(
            onPressed: isLoading
                ? null
                : () => context.read<SupportChatCubit>().getOrCreate(),
            child: isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.support_agent_outlined),
          );
        },
      ),
    );
  }
}
