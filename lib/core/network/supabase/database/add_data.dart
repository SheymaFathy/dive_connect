import 'dart:developer';
import 'package:dive_connect/core/di/dependancy_injection.dart';
import 'package:dive_connect/core/error/supabase_exceptions.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> addData({required String tableName, required Map<String, dynamic> data}) async {
  final supabase = getIt<SupabaseClient>();

  log('📤 addData request: table=$tableName, data=$data');

  try {
    final response = await supabase.from(tableName).upsert(data).select();

    log('📥 addData response: isEmpty=${response.isEmpty}, length=${response.length}');

    if (response.isEmpty) {
      log('⚠️ addData: Empty response (insert may have succeeded - RLS can block SELECT)');
    } else {
      log('✅ addData: Success, rows=${response.length}');
    }
  } on PostgrestException catch (e) {
    log('❌ addData PostgrestException: ${e.message}');
    throw SupabaseExceptions(errorMessage: '❌ Error while adding data: ${e.message}');
  } catch (e) {
    log('❌ addData error: $e');
    throw SupabaseExceptions(errorMessage: '❌ Error while adding data: $e');
  }
}
