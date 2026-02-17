import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../routes/app_pages.dart';
import '../../common/controllers/file_upload_controller.dart';

class ProfileController extends GetxController {
  final AuthRepository _authRepository = Get.find<AuthRepository>();

  final user = Rxn<User>();

  @override
  void onInit() {
    super.onInit();
    user.value = _authRepository.currentUser;
    // Listen to auth changes in case user updates profile elsewhere or re-authenticates
    _authRepository.authStateChanges.listen((u) {
      user.value = u;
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

  void pickAndUploadAvatar() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      final File file = File(image.path);
      String path =
          'user_avatars/${user.value!.uid}/${DateTime.now().millisecondsSinceEpoch}_${image.name}';

      final FileUploadController fileUploadController =
          Get.find<FileUploadController>();

      String? downloadUrl = await fileUploadController.uploadFile(file, path);

      if (downloadUrl != null) {
        await user.value!.updatePhotoURL(downloadUrl);
        await user.value!.reload();
        user.value = _authRepository.currentUser;
      }
    }
  }
}
