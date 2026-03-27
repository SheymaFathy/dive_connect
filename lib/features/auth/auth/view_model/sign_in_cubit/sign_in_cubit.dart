import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:dive_connect/core/app_route/route_names.dart';
import 'package:dive_connect/core/cache/cache_helper.dart';
import 'package:dive_connect/core/di/dependancy_injection.dart';
import 'package:dive_connect/core/network/supabase/auth/sign_in_with_password.dart';
import 'package:dive_connect/core/network/supabase/auth/sync_user_profile.dart';
import 'package:dive_connect/features/auth/auth/models/user_model.dart';
import 'package:flutter/material.dart';

part 'sign_in_state.dart';

class SignInCubit extends Cubit<SignInState> {
  SignInCubit() : super(SignInInitial());

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final formKey = GlobalKey<ScaffoldState>();

  UserModel? userModel;

  Future<void> signIn() async {
    try {
      emit(SignInLoading());

      await signInWithPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      final isProfileCompleted = await saveUserModel();

      if (!isProfileCompleted) {
        emit(CompleteProfile(message: 'Please complete your profile'));
        return;
      }

      final role = getIt<CacheHelper>().getUserModel()!.role;

      emit(
        SignInSuccess(
          route: role == "tourist"
              ? RouteNames.homeScreen
              : RouteNames.diverHomeScreen,
        ),
      );
    } catch (e) {
      log("SignIn error: $e");
      emit(SignInFailure(errorMessage: e.toString()));
    }
  }

  /// return true => profile completed
  /// return false => profile not completed
  Future<bool> saveUserModel() async {
    final ok = await syncUserProfileToCache();
    if (ok) {
      userModel = getIt<CacheHelper>().getUserModel();
    }
    return ok;
  }
}
