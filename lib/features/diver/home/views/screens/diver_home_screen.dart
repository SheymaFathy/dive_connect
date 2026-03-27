import 'package:dive_connect/core/app_route/route_names.dart';
import 'package:dive_connect/core/cache/cache_helper.dart';
import 'package:dive_connect/core/di/dependancy_injection.dart';
import 'package:dive_connect/core/network/supabase/auth/sync_user_profile.dart';
import 'package:dive_connect/core/notifications/local_notifications_services.dart';
import 'package:dive_connect/core/utilies/assets/lotties/app_lotties.dart';
import 'package:dive_connect/core/utilies/colors/app_colors.dart';
import 'package:dive_connect/core/utilies/extensions/app_extensions.dart';
import 'package:dive_connect/core/utilies/styles/app_text_styles.dart';
import 'package:dive_connect/features/auth/auth/models/user_model.dart';
import 'package:dive_connect/features/diver/courses/view_models/cubit/courses_cubit.dart';
import 'package:dive_connect/features/diver/courses/views/widgets/courses_screen_body.dart';
import 'package:dive_connect/features/diver/tourist_chats/views/widgets/tourist_chats_screen_body.dart';
import 'package:dive_connect/features/diver/tourist_requests/views/widgets/custom_decoration_background.dart';
import 'package:dive_connect/features/diver/tourist_requests/views/widgets/tourist_requests_screen_body.dart';
import 'package:dive_connect/features/tourist/profile/views/widgets/profile_screen_body.dart';
import 'package:dive_connect/generated/locale_keys.g.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'dart:ui';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DiverHomeScreen extends StatefulWidget {
  const DiverHomeScreen({super.key});

  @override
  State<DiverHomeScreen> createState() => _DiverHomeScreenState();
}

class _DiverHomeScreenState extends State<DiverHomeScreen> {
  UserModel? _userModel;
  RealtimeChannel? _userStatusChannel;

  static final _screens = [
    TouristRequestsScreenBody(),
    TouristChatsScreenBody(),
    BlocProvider(
      create: (context) => CoursesCubit(),
      child: CoursesScreenBody(),
    ),
    ProfileScreenBody(),
  ];

  int _selectedIndex = 0;

  void _updateSelectedIndex(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  void initState() {
    super.initState();
    _userModel = getIt<CacheHelper>().getUserModel();
    _subscribeToUserApproval();
  }

  void _subscribeToUserApproval() {
    final uid = getIt<SupabaseClient>().auth.currentUser?.id;
    if (uid == null) return;

    _userStatusChannel = getIt<SupabaseClient>()
        .channel('diver_user_status_$uid')
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'users',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'id',
            value: uid,
          ),
          callback: (payload) async {
            final newStatus = payload.newRecord['status']?.toString();
            if (newStatus != UserStatus.approved.name) return;

            await LocalNotificationsServices.showBasicNotification(
              id: 902,
              title: 'تم قبول حسابك',
              body: 'يمكنك الآن استخدام التطبيق بكامل الميزات.',
            );
            await syncUserProfileToCache();
            if (!mounted) return;
            setState(() {
              _userModel = getIt<CacheHelper>().getUserModel();
            });
          },
        )
        .subscribe();
  }

  @override
  void dispose() {
    _userStatusChannel?.unsubscribe();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userModel = _userModel;
    if (userModel == null) {
      return const Scaffold(body: SizedBox.shrink());
    }
    return Scaffold(
      body: userModel.status == UserStatus.pending
          ? WaitingForApprovalScreen()
          : Stack(
              children: [
                CustomDecorationBackground(
                  child: _screens[_selectedIndex],
                ),
                buildNavigationBar(context),
              ],
            ),
    );
  }

  Widget buildNavigationBar(BuildContext context) {
    return Positioned(
      bottom: context.screenHeight * 0.01,
      left: context.screenWidth * 0.05,
      right: context.screenWidth * 0.05,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
          child: Container(
            height: context.screenHeight * 0.085,
            decoration: BoxDecoration(
              color: AppColors.secondryColor.withOpacity(0.7),
              borderRadius: BorderRadius.circular(32),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                NavItem(
                  icon: Icons.home,
                  label: LocaleKeys.home.tr(),
                  index: 0,
                  isSelected: _selectedIndex == 0,
                  onTap: _updateSelectedIndex,
                ),
                NavItem(
                  icon: CupertinoIcons.chat_bubble_text_fill,
                  label: LocaleKeys.messages.tr(), // "Messages",
                  index: 1,
                  isSelected: _selectedIndex == 1,
                  onTap: _updateSelectedIndex,
                ),
                NavItem(
                  icon: CupertinoIcons.folder_solid,
                  label: "Courses",
                  index: 2,
                  isSelected: _selectedIndex == 2,
                  onTap: _updateSelectedIndex,
                ),
                NavItem(
                  icon: Icons.person,
                  label: LocaleKeys.profile.tr(),
                  index: 3,
                  isSelected: _selectedIndex == 3,
                  onTap: _updateSelectedIndex,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final int index;
  final bool isSelected;
  final void Function(int) onTap;

  const NavItem({
    super.key,
    required this.icon,
    required this.label,
    required this.index,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onTap(index),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(context.screenHeight * 0.01),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: isSelected ? Colors.white : Colors.grey.shade400,
              size: context.screenHeight * 0.04,
            ),
          ),
          Text(
            label,
            style: AppTextStyles.title12White500.copyWith(
              fontSize: 10,
              color: isSelected ? Colors.white : Colors.grey.shade400,
            ),
          ),
        ],
      ),
    );
  }
}

////////////////////////////////
class WaitingForApprovalScreen extends StatelessWidget {
  const WaitingForApprovalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomDecorationBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                /// Lottie Animation
                Lottie.asset(
                  AppLotties.waitingLottie,
                  height: 220,
                  repeat: true,
                ),

                const SizedBox(height: 32),

                /// Title
                const Text(
                  'Waiting for Approval',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 16),

                /// Description
                const Text(
                  'Your account is currently under review.\n'
                  'Our team is checking your information.\n'
                  'You will be notified once your account is approved.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 40),

                /// Optional Logout Button
                OutlinedButton(
                  onPressed: () {
                    context.pushNamedAndRemoveUntil(RouteNames.authScreen);
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.white),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 32, vertical: 12),
                  ),
                  child: const Text(
                    'Logout',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
