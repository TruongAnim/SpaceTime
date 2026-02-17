import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../routes/app_pages.dart';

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
}
