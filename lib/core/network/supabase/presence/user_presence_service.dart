import 'package:dive_connect/core/di/dependancy_injection.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// يحدّث last_seen للمستخدم الحالي في user_presence
/// يُستدعى عند فتح شاشة الرسائل أو بشكل دوري (heartbeat)
Future<void> updateUserPresence() async {
  final userId = getIt<SupabaseClient>().auth.currentUser?.id;
  if (userId == null) return;

  try {
    await getIt<SupabaseClient>()
        .from('user_presence')
        .upsert(
          {'user_id': userId, 'last_seen': DateTime.now().toUtc().toIso8601String()},
          onConflict: 'user_id',
        );
  } catch (_) {}
}
