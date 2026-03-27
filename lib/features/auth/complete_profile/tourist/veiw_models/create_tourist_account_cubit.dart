import 'dart:developer';
import 'dart:io';
import 'package:dive_connect/core/di/dependancy_injection.dart';
import 'package:dive_connect/core/helper/pick_image_or_file.dart';
import 'package:dive_connect/core/network/supabase/database/add_data.dart';
import 'package:dive_connect/core/network/supabase/storage/upload_file.dart';
import 'package:dive_connect/features/auth/complete_profile/tourist/views/widgets/create_tourist_account_frist_step.dart';
import 'package:dive_connect/features/auth/complete_profile/tourist/views/widgets/create_tourist_account_second_step.dart';
import 'package:dive_connect/features/auth/complete_profile/tourist/views/widgets/create_tourist_account_third_step.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
part 'create_tourist_account_state.dart';

class CreateTouristAccountCubit extends Cubit<CreateTouristAccountState> {
  CreateTouristAccountCubit({required this.userId})
      : super(CreateTouristAccountInitial()) {
    log("User Id$userId");
  }
  final String userId;
  List<Widget> steps = [
    CreateTouristAccountFristStep(),
    CreateTouristAccountSecondStep(),
    CreateTouristAccountThirdStep(),
  ];

  int _step = 0;
  int get step => _step;

  void nextStep() {
    if (_step < steps.length - 1) {
      _step++;
      emit(CreateTouristAccountChangeStep(step: _step));
    } else {
      submitTouristProfile(userId: userId);
    }
  }

  void previousStep() {
    if (_step > 0) {
      _step--;
      emit(CreateTouristAccountChangeStep(step: _step));
    } else {
      emit(BackFromCompleteTouristProfile());
    }
  }

  //
  void updateTypeOfDivingPreferd(String value) {
    divingPreferred = value;
    emit(CreateTouristAccountUpdated());
  }

  void updateDivingLevel(String value) {
    divingLevel = value;
    emit(CreateTouristAccountUpdated());
  }

  void updateHaveDivingCertificate(String value) {
    haveDivingCertificate = value;
    emit(CreateTouristAccountUpdated());
  }

  void updatePreferdContactMEthod(String value) {
    preferredContact = value;
    emit(CreateTouristAccountUpdated());
  }

  void updateHaveDivingInsurance(String value) {
    haveDivingInsurance = value;
    emit(CreateTouristAccountUpdated());
  }

  // Controllers
  final fullNameController = TextEditingController();
  final phoneNumberController = TextEditingController();
  final dateOfBirthController = TextEditingController();
  final nationalityController = TextEditingController(text: "Egypt");
  final currentLocationController = TextEditingController(text: "Marsa Allam");
  final healthConditionsController = TextEditingController();
  List<String> languagesSpoken = [];

  // Select Options
  String? divingPreferred;
  final List<String> divingPreferredList = [
    "Snorkeling",
    "Recreational Diving",
    "Deep Diving",
    "Shark Diving",
    "Others"
  ];

  String? divingLevel;
  final List<String> divingLevelList = [
    "Beginner",
    "Intermediate",
    "Advanced",
  ];

  String? haveDivingCertificate;
  final List<String> haveDivingCertificateList = [
    "Yes",
    "No",
  ];

  String? preferredContact;
  final List<String> preferredContactList = [
    "phone call",
    "whats app",
    "email",
  ];

  String? haveDivingInsurance;
  final List<String> haveDivingInsuranceList = [
    "Yes",
    "No",
  ];
  File? image;
  Future<void> pickImage({required BuildContext context}) async {
    emit(CreateTouristAccountLoadingPickImage());
    await pickFile(
      context: context,
      onSuccess: (file) {
        image = file;
        emit(CreateTouristAccountSuccessPickImage());
      },
      onError: (error) =>
          emit(CreateTouristAccountFailedPickImage(error: error)),
    );
  }

  Future<void> submitTouristProfile({required String userId}) async {
    log('📋 [Tourist] submitTouristProfile START, userId=$userId');

    final validationChecks = {
      'fullName': fullNameController.text.trim().isNotEmpty,
      'phoneNumber': phoneNumberController.text.trim().isNotEmpty,
      'nationality': nationalityController.text.trim().isNotEmpty,
      'preferredContact': preferredContact != null,
      'haveDivingInsurance': haveDivingInsurance != null,
      'haveDivingCertificate': haveDivingCertificate != null,
      'divingLevel': divingLevel != null,
      'divingPreferred': divingPreferred != null,
      'image': image != null,
    };
    log('📋 [Tourist] validation: $validationChecks');

    if (validationChecks.values.any((v) => !v)) {
      final missing = validationChecks.entries
          .where((e) => !e.value)
          .map((e) => e.key)
          .toList();
      log('❌ [Tourist] validation FAILED - missing: $missing');
      emit(CreateTouristAccountFailed(
        error: "Please fill all required fields. Missing: ${missing.join(', ')}",
      ));
      return;
    }

    log('✅ [Tourist] validation PASSED');
    emit(CreateTouristAccountLoading());

    try {
      log('📤 [Tourist] uploading image...');
      final file = await uploadFileToSupabaseStorage(file: image!);

      final profileData = {
        'user_id': userId,
        'full_name': fullNameController.text.trim(),
        'phone_number': phoneNumberController.text.trim(),
        'nationality': nationalityController.text.trim(),
        'current_location': currentLocationController.text.trim(),
        'profile_image_url': file,
        'date_of_birth': dateOfBirthController.text.isEmpty
            ? null
            : DateTime.parse(dateOfBirthController.text).toIso8601String().split('T').first,
        'health_conditions': healthConditionsController.text.trim().isEmpty
            ? null
            : healthConditionsController.text.trim(),
        'has_diving_insurance': haveDivingInsurance == "Yes",
        'has_diving_certificate': haveDivingCertificate == "Yes",
        'preferred_contact_method': preferredContact ?? '',
        'diving_level': divingLevel ?? '',
        'diving_type_preferred': divingPreferred ?? '',
        'languages': languagesSpoken,
      };
      log('📤 [Tourist] addData request: $profileData');

      await addData(tableName: 'tourists_profiles', data: profileData);

      await getIt<SupabaseClient>().from("users").update({"image": file}).match({'id': userId});

      log('✅ [Tourist] submitTouristProfile SUCCESS');
      emit(CreateTouristAccountSuccess());
    } catch (e, st) {
      log('❌ [Tourist] submitTouristProfile FAILED: $e');
      log('❌ [Tourist] stackTrace: $st');
      emit(CreateTouristAccountFailed(error: e.toString()));
    }
  }
}
