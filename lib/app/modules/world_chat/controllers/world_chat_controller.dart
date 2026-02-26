import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import '../../../data/models/world_chat_message_model.dart';
import '../../../data/models/message_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/user_repository.dart';
import '../../../data/repositories/world_chat_repository.dart';
import '../../../data/models/user_model.dart';

import '../../common/controllers/file_upload_controller.dart';
import '../../../core/utils/app_utils.dart';

class WorldChatController extends GetxController {
  final WorldChatRepository _worldChatRepository =
      Get.find<WorldChatRepository>();
  final AuthRepository _authRepository = Get.find<AuthRepository>();
  final FileUploadController _fileUploadController =
      Get.find<FileUploadController>();
  final UserRepository _userRepository = Get.find<UserRepository>();

  late String currentUserId;
  final Rxn<UserModel> userModel = Rxn<UserModel>();

  final messages = <WorldChatMessageModel>[].obs;
  final textController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  final Rxn<WorldChatMessageModel> selectedMessage =
      Rxn<WorldChatMessageModel>();

  void toggleMessageSelection(WorldChatMessageModel message) {
    if (selectedMessage.value?.id == message.id) {
      selectedMessage.value = null;
    } else {
      selectedMessage.value = message;
    }
  }

  void unselectMessage() {
    selectedMessage.value = null;
  }

  Future<void> copySelectedMessage() async {
    final msg = selectedMessage.value;
    if (msg != null && msg.content != null) {
      if (msg.type == null || msg.type == MessageType.text) {
        await Clipboard.setData(ClipboardData(text: msg.content!));
        Get.snackbar(
          'Copied',
          'Message copied to clipboard',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 2),
        );
      }
    }
    unselectMessage();
  }

  Future<void> deleteSelectedMessage() async {
    final msg = selectedMessage.value;
    if (msg != null && msg.id != null) {
      await _worldChatRepository.deleteMessage(msg.id!);
    }
    unselectMessage();
  }

  Future<void> updateSelectedMessage(String newContent) async {
    final msg = selectedMessage.value;
    if (msg != null && msg.id != null) {
      await _worldChatRepository.updateMessage(msg.id!, newContent);
    }
    unselectMessage();
  }

  @override
  void onInit() {
    super.onInit();
    final user = _authRepository.currentUser;
    currentUserId = user!.uid;
    userModel.bindStream(_userRepository.getUserStream(user.uid));

    messages.bindStream(_worldChatRepository.getMessages());
  }

  void sendMessage({
    String? content,
    MessageType type = MessageType.text,
    String? url,
    String? fileName,
    int? fileSize,
  }) async {
    if ((content == null || content.trim().isEmpty) && url == null) return;

    final message = WorldChatMessageModel(
      senderId: currentUserId,
      senderName: userModel.value?.name ?? 'Unknown',
      senderAvatar: userModel.value?.photoUrl,
      content: url ?? content,
      type: type,
      createdAt: DateTime.now(),
      fileName: fileName,
      fileSize: fileSize,
    );

    // Clear input immediately if text
    if (type == MessageType.text) {
      textController.clear();
    }

    await _worldChatRepository.sendMessage(message);
  }

  Future<void> pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles();

    if (result != null) {
      final fileData = result.files.single;
      File file = File(fileData.path!);
      String safeName = AppUtil.sanitizeFileName(fileData.name);
      String path =
          'world_chat_files/${DateTime.now().millisecondsSinceEpoch}_$safeName';

      String? downloadUrl = await _fileUploadController.uploadFile(file, path);

      if (downloadUrl != null) {
        final isImage = AppUtil.isImage(fileData.name);
        final isVideo = AppUtil.isVideo(fileData.name);

        MessageType type = MessageType.file;
        if (isImage) type = MessageType.image;
        if (isVideo) type = MessageType.video;

        sendMessage(
          url: downloadUrl,
          type: type,
          fileName: fileData.name,
          fileSize: fileData.size,
        );
      }
    }
  }

  Future<void> pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      final File file = File(image.path);
      String safeName = AppUtil.sanitizeFileName(image.name);
      int size = await image.length();

      String path =
          'world_chat_images/${DateTime.now().millisecondsSinceEpoch}_$safeName';

      String? downloadUrl = await _fileUploadController.uploadFile(file, path);

      if (downloadUrl != null) {
        sendMessage(
          url: downloadUrl,
          type: MessageType.image,
          fileName: image.name,
          fileSize: size,
        );
      }
    }
  }
}
