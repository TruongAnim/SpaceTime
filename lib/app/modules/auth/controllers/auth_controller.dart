import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/user_repository.dart';
import '../../../routes/app_pages.dart';

class AuthController extends GetxController {
  final AuthRepository _authRepository = Get.find<AuthRepository>();
  final UserRepository _userRepository = Get.find<UserRepository>();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final nameController = TextEditingController();

  final isLogin = true.obs;
  final isLoading = false.obs;

  void toggleView() {
    isLogin.value = !isLogin.value;
  }

  Future<void> submit() async {
    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      Get.snackbar('Error', 'Please fill all fields');
      return;
    }

    if (!isLogin.value && nameController.text.isEmpty) {
      Get.snackbar('Error', 'Please enter your name');
      return;
    }

    isLoading.value = true;
    try {
      if (isLogin.value) {
        await _authRepository.signInWithEmail(
          emailController.text.trim(),
          passwordController.text.trim(),
        );
      } else {
        final user = await _authRepository.signUpWithEmail(
          emailController.text.trim(),
          passwordController.text.trim(),
        );

        if (user != null) {
          final newUser = UserModel(
            uid: user.uid,
            email: user.email,
            name: nameController.text.trim(),
            photoUrl: user.photoURL ?? '',
            isOnline: true,
            lastActive: DateTime.now(),
          );
          await _userRepository.saveUser(newUser);
        }
      }
      Get.offAllNamed(Routes.HOME);
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> googleSignIn() async {
    isLoading.value = true;
    try {
      final user = await _authRepository.signInWithGoogle();
      if (user != null) {
        // Check if user exists, if not create
        var userModel = await _userRepository.getUser(user.uid);
        if (userModel == null) {
          final newUser = UserModel(
            uid: user.uid,
            email: user.email,
            name: user.displayName,
            photoUrl: user.photoURL,
            isOnline: true,
            lastActive: DateTime.now(),
          );
          await _userRepository.saveUser(newUser);
        }
        Get.offAllNamed(Routes.HOME);
      }
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}
