import 'package:dive_connect/core/app_route/route_names.dart';
import 'package:dive_connect/core/cache/cache_helper.dart';
import 'package:dive_connect/core/constants/app_constants.dart';
import 'package:dive_connect/core/di/dependancy_injection.dart';
import 'package:dive_connect/core/network/supabase/auth/sync_user_profile.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// ينتظر استعادة جلسة Supabase، يملأ الكاش إن لزم، ثم يُرجع أول شاشة يجب عرضها.
/// لا يستخدم شاشة الـ splash — مباشرة للوجهة المناسبة.
Future<String> resolveLaunchRoute() async {
  await _waitForAuthSession();

  final cache = getIt<CacheHelper>();
  final client = getIt<SupabaseClient>();

  if (client.auth.currentSession != null && cache.getUserModel() == null) {
    await syncUserProfileToCache();
  }

  return _computeLaunchRoute();
}

String _computeLaunchRoute() {
  final cache = getIt<CacheHelper>();
  final seenOnboarding =
      cache.getData(key: AppConstants.seeOnboardingScreen) ?? false;
  final acceptedDisclaimer =
      cache.getData(key: AppConstants.acceptedDisclaimer) ?? false;

  if (!seenOnboarding) return RouteNames.onBoardingScreen;
  if (!acceptedDisclaimer) return RouteNames.disclaimerScreen;

  final session = getIt<SupabaseClient>().auth.currentSession;
  final userModel = cache.getUserModel();

  if (session != null && userModel != null) {
    return userModel.role == 'tourist'
        ? RouteNames.homeScreen
        : RouteNames.diverHomeScreen;
  }

  return RouteNames.SelectUserRole;
}

Future<void> _waitForAuthSession() async {
  final client = getIt<SupabaseClient>();
  for (var i = 0; i < 40 && client.auth.currentSession == null; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }
}
