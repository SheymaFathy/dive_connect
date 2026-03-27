import 'package:dive_connect/app/my_app.dart';
import 'package:dive_connect/core/app_route/initial_route.dart';
import 'package:dive_connect/core/cache/cache_helper.dart';
import 'package:dive_connect/core/di/dependancy_injection.dart';
import 'package:dive_connect/core/network/supabase/auth/sync_user_profile.dart';
import 'package:dive_connect/core/notifications/fcm_message_display.dart';
import 'package:dive_connect/core/notifications/fcm_notification.dart';
import 'package:dive_connect/core/notifications/local_notifications_services.dart';
import 'package:dive_connect/firebase_options.dart';
import 'package:dive_connect/generated/codegen_loader.g.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await LocalNotificationsServices.init();
  // على Android: إذا وُجد payload notification يعرضه النظام تلقائياً في الخلفية — لا نكرر
  if (message.notification != null) return;
  await displayRemoteMessageAsLocalNotification(message);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {

    await Future.wait([
      Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform),
      Supabase.initialize(
        url: 'https://diougywgfmfzlzybczbh.supabase.co',
        anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImRpb3VneXdnZm1memx6eWJjemJoIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjQwNTgwMTcsImV4cCI6MjA3OTYzNDAxN30.l6M3BY7UgNzU4LrcgZIoTu6Vzc_Wkn-1yV96OoGfTwg',
      ),
      EasyLocalization.ensureInitialized(),
    ]);

    await setupDI();

    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    await getIt<NotificationsHelper>().initNotifications();
    getIt<NotificationsHelper>().setupFirebaseMessaging();

    FirebaseMessaging.instance.onTokenRefresh.listen((_) async {
      await syncUserProfileToCache();
    });

    final initialRoute = await resolveLaunchRoute();
    final savedLocale = getIt<CacheHelper>().getAppLocale();

    runApp(
      EasyLocalization(
        assetLoader: CodegenLoader(),
        supportedLocales: [
          Locale('en'),
          Locale('ar'),
          Locale('de'),
          Locale('fr'),
          Locale('ru'),
          Locale('pl'),
          Locale('cs'),
        ],
        path: 'assets/lang',
        fallbackLocale: Locale('en'),
        startLocale: savedLocale ?? Locale('en'),
        child: MyApp(initialRoute: initialRoute),
      ),
    );

  } catch (e, stack) {
    print("MAIN ERROR: $e");
    print(stack);
  }
}
