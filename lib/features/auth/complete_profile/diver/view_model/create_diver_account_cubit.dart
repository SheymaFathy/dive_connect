import 'dart:developer';
import 'dart:io';
import 'package:dive_connect/core/di/dependancy_injection.dart';
import 'package:dive_connect/core/helper/pick_image_or_file.dart';
import 'package:dive_connect/core/network/supabase/database/add_data.dart';
import 'package:dive_connect/core/network/supabase/storage/upload_file.dart';
import 'package:dive_connect/features/auth/complete_profile/diver/views/widgets/create_diver_account_fourth_step.dart';
import 'package:dive_connect/features/auth/complete_profile/diver/views/widgets/create_diver_account_frist_step.dart';
import 'package:dive_connect/features/auth/complete_profile/diver/views/widgets/create_diver_account_second_step.dart';
import 'package:dive_connect/features/auth/complete_profile/diver/views/widgets/create_diver_account_third_step.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
part 'create_diver_account_state.dart';

class CreateDiverAccountCubit extends Cubit<CreateDiverAccountState> {
  CreateDiverAccountCubit() : super(CreateDiverAccountInitial());

  int _step = 0;
  get currentStep => _step;

  List<Widget> steps = [
    CreateDiverAccountFristStep(),
    CreateDiverAccountSecondStep(),
    CreateDiverAccountThirdStep(),
    CreateDiverAccountFourthStep(),
  ];

  String divingLocations = "Diving Locations";
  List<String> divingLocationsList = [
    "Hurghada",
    "Sharm El-Sheikh",
    "Dahab",
    "Marsa Allam",
    "Others"
  ];

  String divingCertification = "divingCertifications";
  List<String> divingCertificationsList = [
    "PADI",
    "SSI",
    "CMAS",
    "Others",
  ];

  String tripOffered = "tripOffered";
  List<String> tripOfferedList = [
    "Daily Diving",
    "Wreck Diving",
    "Liveaboard",
    "Shark Diving",
    "Others"
  ];

  String divingEquipment = "divingEquipment";
  List<String> divingEquipmentList = ["Yes", "No"];

  void nextStep() {
    if (_step < steps.length - 1) {
      _step++;
      emit(CreateDiverAccountChangeStep(step: _step));
    } else {
      submitDiverProfile(userId: getIt<SupabaseClient>().auth.currentUser!.id);
    }
  }

  void previousStep() {
    if (_step > 0) {
      _step--;
      emit(CreateDiverAccountChangeStep(step: _step));
    } else {
      emit(BackFromCompleteDiverProfile());
    }
  }

  final fullNameController = TextEditingController();
  final nationalityController = TextEditingController();
  final dateOfBirthController = TextEditingController();
  final phoneNumberController = TextEditingController();
  var languagesSpoken = <String>[];
  final divingCardNumberController = TextEditingController();
  final dateOfExpiryController = TextEditingController();
  final yearOfDivingController = TextEditingController();
  final divingLocationController = TextEditingController();
  final divingCertificationController = TextEditingController();
  final numberOfLoggedDivesController = TextEditingController();
  final typeOfTripsController = TextEditingController();
  final shortSummaryController = TextEditingController();
  final diveCenterNameController = TextEditingController();
  final haveDiveEquipmentController = TextEditingController();

  void updateyearOfDiving(String value) {
    yearOfDivingController.text = value;
    emit(CreateDiverAccountUpdated());
  }

  void updateDivingLocation(String value) {
    divingLocationController.text = value;
    emit(CreateDiverAccountUpdated());
  }

  void updateDivingCertification(String value) {
    divingCertificationController.text = value;
    emit(CreateDiverAccountUpdated());
  }

  void haveDiveEquipment(String value) {
    haveDiveEquipmentController.text = value;
    emit(CreateDiverAccountUpdated());
  }

  void updateNumberOfLoggedDives(String value) {
    numberOfLoggedDivesController.text = value;
    emit(CreateDiverAccountUpdated());
  }

  void updateTypeOfTrips(String value) {
    typeOfTripsController.text = value;
    emit(CreateDiverAccountUpdated());
  }

  File? certificationImage;
  Future<void> pickCertification({required BuildContext context}) async {
    emit(CreateDiverAccountLoadingPickCertificate());
    await pickFile(
      context: context,
      onSuccess: (file) {
        certificationImage = file;
        emit(CreateDiverAccountSuccessPickCertificate(image: file));
      },
      onError: (error) =>
          emit(CreateDiverAccountFailedPickCertificate(error: error)),
    );
  }

  File? image;
  Future<void> pickImage({required BuildContext context}) async {
    emit(CreateDiverAccountLoadingPickImage());
    await pickFile(
      context: context,
      onSuccess: (file) {
        image = file;
        emit(CreateDiverAccountSuccessPickImage(image: file));
      },
      onError: (error) => emit(CreateDiverAccountFailedPickImage(error: error)),
    );
  }

  Future<void> submitDiverProfile({required String userId}) async {
    log('📋 [Diver] submitDiverProfile START, userId=$userId');

    final validationChecks = {
      'fullName': fullNameController.text.trim().isNotEmpty,
      'phoneNumber': phoneNumberController.text.trim().isNotEmpty,
      'divingCardNumber': divingCardNumberController.text.trim().isNotEmpty,
      'dateOfExpiry': dateOfExpiryController.text.trim().isNotEmpty,
      'yearOfDiving': yearOfDivingController.text.trim().isNotEmpty,
      'divingLocation': divingLocationController.text.trim().isNotEmpty,
      'divingCertification': divingCertificationController.text.trim().isNotEmpty,
      'typeOfTrips': typeOfTripsController.text.trim().isNotEmpty,
      'shortSummary': shortSummaryController.text.trim().isNotEmpty,
      'haveDiveEquipment': haveDiveEquipmentController.text.trim().isNotEmpty,
      'certificationImage': certificationImage != null,
      'image': image != null,
    };
    log('📋 [Diver] validation: $validationChecks');

    if (validationChecks.values.any((v) => !v)) {
      final missing = validationChecks.entries
          .where((e) => !e.value)
          .map((e) => e.key)
          .toList();
      log('❌ [Diver] validation FAILED - missing: $missing');
      emit(CreateDiverAccountFailed(
        error: "Please fill all required fields. Missing: ${missing.join(', ')}",
      ));
      return;
    }

    log('✅ [Diver] validation PASSED');
    emit(CreateDiverAccountLoading());

    try {
      log('📤 [Diver] uploading profile image...');
      final file = await uploadFileToSupabaseStorage(file: image!);

      log('📤 [Diver] uploading certification image...');
      final certUrl = await uploadFileToSupabaseStorage(file: certificationImage!);

      final profileData = {
        'user_id': userId,
        'full_name': fullNameController.text.trim(),
        'phone_number': phoneNumberController.text.trim(),
        'date_of_birth': dateOfBirthController.text.isEmpty
            ? null
            : DateTime.parse(dateOfBirthController.text).toIso8601String().split('T').first,
        'nationality': nationalityController.text.isEmpty ? "Egyption" : nationalityController.text.trim(),
        'profile_image_url': file,
        'cdws_card_number': divingCardNumberController.text.trim(),
        'cdws_card_expiry_date': DateTime.parse(dateOfExpiryController.text).toIso8601String().split('T').first,
        'cdws_card_photo_url': certUrl,
        'diving_experience_years': int.parse(yearOfDivingController.text),
        'number_of_logged_dives': numberOfLoggedDivesController.text.isEmpty
            ? null
            : int.parse(numberOfLoggedDivesController.text),
        'diving_locations': divingLocationController.text,
        'certifications': divingCertificationController.text,
        'languages': languagesSpoken,
        'provides_equipment': haveDiveEquipmentController.text == "Yes",
        'trip_types': typeOfTripsController.text.trim(),
        'summary': shortSummaryController.text.trim().isEmpty ? null : shortSummaryController.text.trim(),
        'affiliated_dive_center': diveCenterNameController.text.trim().isEmpty ? null : diveCenterNameController.text.trim(),
      };
      log('📤 [Diver] addData request: $profileData');

      await addData(tableName: 'divers_profiles', data: profileData);

      await getIt<SupabaseClient>().from("users").update({"image": file}).match({'id': userId});

      log('✅ [Diver] submitDiverProfile SUCCESS');
      emit(CreateDiverAccountSuccess());
    } catch (e, st) {
      log('❌ [Diver] submitDiverProfile FAILED: $e');
      log('❌ [Diver] stackTrace: $st');
      emit(CreateDiverAccountFailed(error: e.toString()));
    }
  }
}
