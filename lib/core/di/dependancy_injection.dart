import 'package:dive_connect/core/cache/cache_helper.dart';
import 'package:dive_connect/core/helper/translation_services.dart';
import 'package:dive_connect/core/notifications/fcm_notification.dart';
import 'package:dive_connect/core/notifications/local_notifications_services.dart';
import 'package:dive_connect/features/chat/data/repositories/chat_repository.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final getIt = GetIt.instance;

Future<void> setupDI() async {
  getIt.registerLazySingleton(() => Supabase.instance.client);
  getIt.registerLazySingleton(() => ChatRepository(getIt<SupabaseClient>()));
  final cacheHelper = CacheHelper();
  await cacheHelper.init();
  getIt.registerSingleton<CacheHelper>(cacheHelper);
  getIt.registerLazySingleton(() => NotificationsHelper());
  getIt.registerLazySingleton(() => FirebaseMessaging.instance);
  getIt.registerLazySingleton(() => LocalNotificationsServices());
  getIt.registerLazySingleton(() => TranslationService());
}
