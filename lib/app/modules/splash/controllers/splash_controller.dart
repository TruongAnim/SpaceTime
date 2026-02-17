import 'package:get/get.dart';

class SplashController extends GetxController {
  final isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    _startLoading();
  }

  void _startLoading() async {
    // Simulate loading
    await Future.delayed(const Duration(seconds: 3));
    isLoading.value = false;
    // Navigate to next screen if needed, e.g., Routes.HOME
    // Get.offNamed(Routes.HOME);
  }
}
