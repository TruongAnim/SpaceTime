import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import '../../../core/values/app_colors.dart';
import '../../../data/models/chat_room_model.dart';
import '../../../data/repositories/chat_repository.dart';
import '../../../routes/app_pages.dart';
import '../../common/controllers/file_upload_controller.dart';
import '../../common/widgets/pin_code_view.dart';
import '../../common/widgets/set_pin_view.dart';
import '../../home/controllers/home_controller.dart';

class ChatInfoController extends GetxController {
  final ChatRoomModel chatRoom = Get.arguments;
  late Rx<ChatRoomModel> room;
  final ChatRepository _chatRepository = Get.find<ChatRepository>();
  final FileUploadController _fileUploadController =
      Get.find<FileUploadController>();
  final HomeController _homeController = Get.find<HomeController>();

  @override
  void onInit() {
    super.onInit();
    room = chatRoom.obs;
  }

  void updateRoom() async {
    await _chatRepository.updateChatRoom(room.value);
    room.refresh();
    // Also update in home controller if needed
    // _homeController.chatRooms.refresh(); // Or similar
  }

  void pickAndUploadThumb() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      final File file = File(image.path);
      String path =
          'chat_rooms_thumbs/${DateTime.now().millisecondsSinceEpoch}_${image.name}';

      Get.dialog(
        const Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      String? downloadUrl = await _fileUploadController.uploadFile(file, path);

      Get.back(); // Close loading dialog

      if (downloadUrl != null) {
        room.value.thumb = downloadUrl;
        updateRoom();
      }
    }
  }

  void editName() {
    final TextEditingController nameController = TextEditingController(
      text: room.value.name,
    );
    Get.defaultDialog(
      title: "Edit Chat Name",
      backgroundColor: AppColors.surface,
      titleStyle: const TextStyle(color: AppColors.text),
      content: TextField(
        controller: nameController,
        style: const TextStyle(color: AppColors.text),
        decoration: const InputDecoration(
          hintText: "Enter chat name",
          hintStyle: TextStyle(color: AppColors.textSecondary),
          filled: true,
          fillColor: AppColors.inputBackground,
          border: OutlineInputBorder(),
        ),
      ),
      textCancel: "Cancel",
      textConfirm: "Save",
      confirmTextColor: Colors.white,
      buttonColor: AppColors.primary,
      onConfirm: () {
        if (nameController.text.trim().isNotEmpty) {
          room.value.name = nameController.text.trim();
          updateRoom();
          Get.back();
        }
      },
    );
  }

  void toggleLock() async {
    // Check if user has PIN
    final userModel = _homeController.userModel.value;

    if (userModel?.pin == null || userModel!.pin!.isEmpty) {
      Get.defaultDialog(
        title: "Set PIN Required",
        middleText: "You need to set a PIN to lock chats.",
        backgroundColor: AppColors.surface,
        titleStyle: const TextStyle(color: AppColors.text),
        middleTextStyle: const TextStyle(color: AppColors.textSecondary),
        textConfirm: "Set PIN",
        confirmTextColor: Colors.white,
        buttonColor: AppColors.primary,
        onConfirm: () {
          Get.back();
          Get.to(
            () => SetPinView(
              onSuccess: () {
                Get.back();
              },
            ),
          );
        },
      );
      return;
    }

    // Logic to lock/unlock
    if (room.value.isLocked == true) {
      // Unlock: Verify PIN first
      Get.to(
        () => PinCodeView(
          correctPin: userModel.pin!,
          onSuccess: () {
            room.value.isLocked = false;
            updateRoom();
            Get.back(); // Back from PinCodeView
            Get.snackbar(
              "Success",
              "Chat unlocked",
              backgroundColor: Colors.green,
              colorText: Colors.white,
            );
          },
        ),
      );
    } else {
      room.value.isLocked = true;
      updateRoom();
      Get.snackbar(
        "Success",
        "Chat locked",
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    }
  }

  void deleteChat() {
    Get.defaultDialog(
      title: "Delete Chat",
      middleText:
          "Are you sure you want to delete this chat room? This action cannot be undone.",
      backgroundColor: AppColors.surface,
      titleStyle: const TextStyle(
        color: AppColors.text,
        fontWeight: FontWeight.bold,
      ),
      middleTextStyle: const TextStyle(color: AppColors.textSecondary),
      textCancel: "Cancel",
      textConfirm: "Delete",
      confirmTextColor: Colors.white,
      buttonColor: Colors.red,
      onConfirm: () async {
        Get.back(); // Close dialog first
        await _chatRepository.deleteChatRoom(room.value.id!);
        // Navigate back to home. Since we are in chat_info, we need to go back possibly twice (chat_info -> chat -> home)
        // Or just offAllNamed
        Get.offAllNamed(Routes.HOME);
        Get.snackbar(
          "Success",
          "Chat room deleted",
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      },
    );
  }
}
