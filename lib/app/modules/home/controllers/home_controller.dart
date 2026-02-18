import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/values/app_colors.dart';
import '../../../data/models/chat_room_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/chat_repository.dart';
import '../../../routes/app_pages.dart';
import '../widgets/create_self_chat_dialog.dart';
import '../../common/widgets/pin_code_view.dart';

class HomeController extends GetxController {
  final ChatRepository _chatRepository = Get.find<ChatRepository>();
  final AuthRepository _authRepository = Get.find<AuthRepository>();

  final chatRooms = <ChatRoomModel>[].obs;
  final RxInt selectedIndex = 0.obs;
  final RxBool isUnlocked = false.obs;

  List<ChatRoomModel> get multiUserRooms => chatRooms
      .where(
        (room) =>
            (room.users?.length ?? 0) >= 2 &&
            (room.isLocked == null || !room.isLocked!),
      )
      .toList();

  List<ChatRoomModel> get selfChatRooms => chatRooms
      .where(
        (room) =>
            (room.users?.length ?? 0) == 1 &&
            (room.isLocked == null || !room.isLocked!),
      )
      .toList();

  List<ChatRoomModel> get lockedRooms =>
      chatRooms.where((room) => room.isLocked == true).toList();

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
    if (index == 2) {
      if (isUnlocked.value) {
        selectedIndex.value = index;
      } else {
        _showLockDialog();
      }
    } else {
      selectedIndex.value = index;
    }
  }

  void _showLockDialog() {
    Get.defaultDialog(
      title: "Locked Chats",
      middleText: "Enter PIN to access locked chats.",
      backgroundColor: AppColors.surface,
      titleStyle: const TextStyle(color: AppColors.text),
      middleTextStyle: const TextStyle(color: AppColors.textSecondary),
      textConfirm: "Unlock",
      confirmTextColor: Colors.white,
      buttonColor: AppColors.primary,
      onConfirm: () {
        Get.back(); // Close dialog
        Get.to(
          () => PinCodeView(
            onSuccess: () {
              isUnlocked.value = true;
              selectedIndex.value = 2; // Switch to locked tab
              Get.back(); // Back from PIN view
            },
          ),
        );
      },
    );
  }

  void openChat(String chatId) {
    Get.toNamed(Routes.CHAT, arguments: chatId);
  }

  void logout() async {
    await _authRepository.signOut();
    Get.offAllNamed(Routes.LOGIN);
  }

  void startNewChat() {
    if (selectedIndex.value == 2) return; // Do nothing for locked tab
    if (selectedIndex.value == 1) {
      _showSelfChatDialog();
    } else {
      Get.toNamed(Routes.SEARCH);
    }
  }

  void _showSelfChatDialog() {
    Get.dialog(
      CreateSelfChatDialog(
        onCreate: (name, thumb) async {
          final String chatRoomId = DateTime.now().millisecondsSinceEpoch
              .toString();
          final String currentUid = _authRepository.currentUser!.uid;

          final newRoom = ChatRoomModel(
            id: chatRoomId,
            users: [currentUid],
            lastMessage: '',
            lastMessageTime: DateTime.now(),
            unreadCount: {currentUid: 0},
            name: name,
            thumb: thumb,
            targetUserId: currentUid, // It's a self chat
          );

          await _chatRepository.createChatRoom(newRoom);
          openChat(chatRoomId);
        },
      ),
    );
  }
}
