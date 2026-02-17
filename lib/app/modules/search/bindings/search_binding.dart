import 'package:get/get.dart';
import '../controllers/search_app_controller.dart';

class SearchBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SearchAppController>(() => SearchAppController());
  }
}
