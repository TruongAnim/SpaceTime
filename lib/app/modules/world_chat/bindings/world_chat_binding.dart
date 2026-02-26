import 'package:get/get.dart';
import '../controllers/world_chat_controller.dart';

class WorldChatBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<WorldChatController>(() => WorldChatController());
  }
}
