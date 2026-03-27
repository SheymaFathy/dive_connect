import 'dart:io';
import 'package:dive_connect/core/di/dependancy_injection.dart';
import 'package:dive_connect/core/helper/location/get_current_location.dart';
import 'package:dive_connect/core/helper/location/location_permission.dart';
import 'package:dive_connect/core/helper/pick_image.dart';
import 'package:dive_connect/core/network/supabase/database/add_data.dart';
import 'package:dive_connect/core/network/supabase/storage/upload_file.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
part 'add_trip_state.dart';

class AddTripCubit extends Cubit<AddTripState> {
  AddTripCubit() : super(AddTripInitial());
  final tripNameController = TextEditingController();
  final descriptionController = TextEditingController();
  final imageUrlController = TextEditingController();
  final priceController = TextEditingController();
  final tripLocationController = TextEditingController();
  File? file;
  bool enableLocation = false;
  Position? position;
  final formKey = GlobalKey<FormState>();

  Future<void> addTrip() async {
    final formState = formKey.currentState;
    if (formState == null) {
      emit(AddTripFailure(errorMessage: "Form is not ready. Try again."));
      return;
    }
    if (!formState.validate()) {
      return;
    }
    if (file == null) {
      emit(AddTripFailure(errorMessage: "Please add a trip image."));
      return;
    }

    emit(AddTripLoading());
    enableLocation = await requestLocationPermission();
    if (!enableLocation) {
      emit(EnableLocation());
      return;
    }
    try {
      position = await getCurrentLocation();
    } catch (e) {
      emit(AddTripFailure(
        errorMessage:
            "Could not get current location. Enable GPS and try again. (${e.toString()})",
      ));
      return;
    }

    try {
      final uid = getIt<SupabaseClient>().auth.currentUser?.id;
      if (uid == null) {
        emit(AddTripFailure(errorMessage: "You are not signed in."));
        return;
      }

      await addData(
        tableName: "trips",
        data: {
          "diver_id": uid,
          'name': tripNameController.text.trim(),
          'description': descriptionController.text.trim(),
          'image_url': await uploadFileToSupabaseStorage(file: file!),
          'price': double.tryParse(priceController.text) ?? 0.0,
          'trip_location': tripLocationController.text.trim(),
          'trip_lat': position!.latitude,
          'trip_lng': position!.longitude,
          'average_rating': 3.0,
        },
      );
      emit(AddTripSuccess());
    } catch (e) {
      emit(AddTripFailure(errorMessage: e.toString()));
    }
  }

  Future<void> pickTripImage() async {
    try {
      emit(PickImageLoading());
      final pickedFile = await pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        file = File(pickedFile.path);
        emit(PickImageSuccess());
      }
    } on Exception catch (e) {
      emit(PickImageFailure(errorMessage: e.toString()));
    }
  }
}
