import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/user_repository.dart';
import '../../../data/models/user_model.dart';
import '../../../routes/app_pages.dart';
import '../../common/controllers/file_upload_controller.dart';
import '../../../core/values/app_colors.dart';
import 'package:flutter/material.dart';

class ProfileController extends GetxController {
  final AuthRepository _authRepository = Get.find<AuthRepository>();
  final UserRepository _userRepository = Get.find<UserRepository>();

  final user = Rxn<UserModel>();
  final firebaseUser = Rxn<User>();

  @override
  void onInit() {
    super.onInit();
    final cUser = _authRepository.currentUser;
    firebaseUser.value = cUser;

    if (cUser != null) {
      user.bindStream(_userRepository.getUserStream(cUser.uid));
    }

    _authRepository.authStateChanges.listen((u) {
      firebaseUser.value = u;
      if (u != null) {
        user.bindStream(_userRepository.getUserStream(u.uid));
      } else {
        user.value = null;
      }
    });
  }

  void logout() async {
    await _authRepository.signOut();
    Get.offAllNamed(Routes.LOGIN);
  }

  void openSettings() {
    // Navigate to settings or show settings dialog
    // For now, just a placeholder
    Get.snackbar('Settings', 'Settings feature coming soon');
  }

  void editName() {
    final TextEditingController nameController = TextEditingController(
      text: user.value?.name ?? '',
    );

    Get.defaultDialog(
      title: 'Edit Name',
      backgroundColor: AppColors.surface,
      titleStyle: const TextStyle(color: AppColors.text),
      content: TextField(
        controller: nameController,
        style: const TextStyle(color: AppColors.text),
        decoration: InputDecoration(
          hintText: 'Enter new name',
          hintStyle: const TextStyle(color: AppColors.textSecondary),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: AppColors.inputBackground,
        ),
      ),
      textConfirm: 'Save',
      confirmTextColor: Colors.white,
      buttonColor: AppColors.primary,
      textCancel: 'Cancel',
      cancelTextColor: AppColors.textSecondary,
      onConfirm: () async {
        final newName = nameController.text.trim();
        if (newName.isNotEmpty) {
          Get.back(); // close dialog

          final currentUserModel = user.value;
          if (currentUserModel != null) {
            currentUserModel.name = newName;
            await _userRepository.saveUser(currentUserModel);
          }

          if (firebaseUser.value != null) {
            await firebaseUser.value!.updateDisplayName(newName);
            await firebaseUser.value!.reload();
          }
        }
      },
    );
  }

  void pickAndUploadAvatar() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null && firebaseUser.value != null) {
      final File file = File(image.path);
      String path =
          'user_avatars/${firebaseUser.value!.uid}/${DateTime.now().millisecondsSinceEpoch}_${image.name}';

      final FileUploadController fileUploadController =
          Get.find<FileUploadController>();

      String? downloadUrl = await fileUploadController.uploadFile(file, path);

      if (downloadUrl != null && firebaseUser.value != null) {
        // Update Firebase Auth (optional, keep it in sync if needed elsewhere, but we only use UserModel)
        await firebaseUser.value!.updatePhotoURL(downloadUrl);
        await firebaseUser.value!.reload();

        // Update UserModel
        final currentUserModel = user.value;
        if (currentUserModel != null) {
          currentUserModel.photoUrl = downloadUrl;
          await _userRepository.saveUser(currentUserModel);
        }
      }
    }
  }
}
