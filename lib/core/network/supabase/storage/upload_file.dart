import 'dart:developer';
import 'dart:io';
import 'package:dive_connect/core/di/dependancy_injection.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';


Future<String> uploadFileToSupabaseStorage({required File file}) async {
  log('📤 uploadFileToSupabaseStorage: file=${file.path}');
  try {
    final fileName = "images/${Uuid().v4()}.jpg";
    await getIt<SupabaseClient>().storage.from('images').upload(fileName, file);
    final url = getIt<SupabaseClient>().storage.from('images').getPublicUrl(fileName);
    log('📥 uploadFileToSupabaseStorage: success, url=$url');
    return url;
  } on Exception catch (e) {
    log('❌ uploadFileToSupabaseStorage error: $e');
    rethrow;
  }
}
