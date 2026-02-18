import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../data/models/chat_room_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/chat_repository.dart';
import '../../../routes/app_pages.dart';

class HomeController extends GetxController {
  final ChatRepository _chatRepository = Get.find<ChatRepository>();
  final AuthRepository _authRepository = Get.find<AuthRepository>();

  final chatRooms = <ChatRoomModel>[].obs;
  final RxInt selectedIndex = 0.obs;

  List<ChatRoomModel> get multiUserRooms =>
      chatRooms.where((room) => (room.users?.length ?? 0) >= 2).toList();

  List<ChatRoomModel> get selfChatRooms =>
      chatRooms.where((room) => (room.users?.length ?? 0) == 1).toList();

  final user = Rxn<User>();

  @override
  void onInit() {
    super.onInit();
    user.value = _authRepository.currentUser;
    user.bindStream(_authRepository.authStateChanges);
    chatRooms.bindStream(
      _chatRepository.getChatRooms(_authRepository.currentUser!.uid),
    );
  }

  void changeTab(int index) {
    selectedIndex.value = index;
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
    Get.toNamed(Routes.SEARCH);
  }
}
