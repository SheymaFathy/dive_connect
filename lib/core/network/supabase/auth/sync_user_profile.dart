import 'dart:developer';

import 'package:dive_connect/core/cache/cache_helper.dart';
import 'package:dive_connect/core/di/dependancy_injection.dart';
import 'package:dive_connect/core/notifications/fcm_notification.dart';
import 'package:dive_connect/features/auth/auth/models/user_model.dart';
import 'package:dive_connect/features/auth/complete_profile/diver/models/diver_model.dart';
import 'package:dive_connect/features/auth/complete_profile/tourist/models/tourist_model.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// يحمّل صف المستخدم وبروفايل السائح/الغواص من السيرفر ويخزّنه محلياً.
/// يُرجع true إذا اكتمل الملف الشخصي (مثل تسجيل الدخول).
Future<bool> syncUserProfileToCache() async {
  try {
    final user = getIt<SupabaseClient>().auth.currentUser;
    if (user == null) return false;
    final userId = user.id;

    final response = await getIt<SupabaseClient>()
        .from('users')
        .select()
        .eq("id", userId)
        .maybeSingle();

    if (response == null) return false;

    final model = UserModel.fromJson(response);
    await getIt<CacheHelper>().saveUserModel(model);

    final role = response['role'];

    if (role == 'diver') {
      final diverResponse = await getIt<SupabaseClient>()
          .from('divers_profiles')
          .select()
          .eq("user_id", userId)
          .maybeSingle();

      if (diverResponse == null) return false;

      await getIt<CacheHelper>()
          .saveDiverModel(DiverModel.fromJson(diverResponse));

      await _subscribeToEmergencyTopic();
    } else {
      final touristResponse = await getIt<SupabaseClient>()
          .from('tourists_profiles')
          .select()
          .eq("user_id", userId)
          .maybeSingle();

      if (touristResponse == null) return false;

      await getIt<CacheHelper>()
          .saveTouristModel(TouristModel.fromJson(touristResponse));
    }

    await _updateUserToken(model);

    return true;
  } catch (e) {
    log("syncUserProfileToCache error: $e");
    return false;
  }
}

Future<void> _subscribeToEmergencyTopic() async {
  try {
    await getIt<NotificationsHelper>()
        .subscribeToTopic(topic: "emergency_assistance");
  } catch (e) {
    log("FCM topic subscribe error: $e");
  }
}

Future<void> _updateUserToken(UserModel userModel) async {
  try {
    final token = await getIt<FirebaseMessaging>().getToken();
    log("new token $token");
    if (token == null) return;

    final currentTokens = userModel.tokens ?? [];

    if (!currentTokens.contains(token)) {
      await getIt<SupabaseClient>()
          .from("users")
          .update({"tokens": [...currentTokens, token]}).eq(
            "id",
            getIt<SupabaseClient>().auth.currentUser!.id,
          );
    }
  } catch (e) {
    log("update token error: $e");
  }
}
