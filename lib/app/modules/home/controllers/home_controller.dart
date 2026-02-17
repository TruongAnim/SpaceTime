import 'package:get/get.dart';
import '../../../data/models/chat_room_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/chat_repository.dart';
import '../../../routes/app_pages.dart';

class HomeController extends GetxController {
  final ChatRepository _chatRepository = Get.find<ChatRepository>();
  final AuthRepository _authRepository = Get.find<AuthRepository>();

  final chatRooms = <ChatRoomModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    chatRooms.bindStream(
      _chatRepository.getChatRooms(_authRepository.currentUser!.uid),
    );
  }

  void openChat(String chatId) {
    Get.toNamed(Routes.CHAT, arguments: chatId);
  }

  void logout() async {
    await _authRepository.signOut();
    Get.offAllNamed(Routes.LOGIN);
  }

  // Allow creating a new chat (for now just a placeholder action or navigate to search)
  void startNewChat() {
    // TODO: Implement user search to start chat
    Get.snackbar('Coming Soon', 'User search feature is coming soon!');
  }
}
