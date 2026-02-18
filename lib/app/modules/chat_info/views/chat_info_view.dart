import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/values/app_colors.dart';
import '../../common/widgets/custom_network_image.dart';
import '../controllers/chat_info_controller.dart';

class ChatInfoView extends GetView<ChatInfoController> {
  const ChatInfoView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Chat Info'),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.text,
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'delete') {
                controller.deleteChat();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'delete',
                child: Text('Delete Chat', style: TextStyle(color: Colors.red)),
              ),
            ],
            icon: const Icon(Icons.more_vert),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 32),
            GestureDetector(
              onTap: controller.pickAndUploadThumb,
              child: Stack(
                children: [
                  Obx(
                    () => CustomNetworkImage(
                      imageUrl: controller.room.value.thumb,
                      width: 120,
                      height: 120,
                      shape: BoxShape.circle,
                      backgroundColor: AppColors.primary.withValues(alpha: 0.2),
                      errorWidget: Icon(
                        Icons.person,
                        size: 60,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.surface, width: 2),
                      ),
                      child: const Icon(
                        Icons.camera_alt,
                        size: 20,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: controller.editName,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Obx(
                    () => Text(
                      controller.room.value.name ?? 'Chat',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.edit,
                    size: 20,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  ListTile(
                    leading: Obx(
                      () => Icon(
                        controller.room.value.isLocked == true
                            ? Icons.lock_open
                            : Icons.lock,
                        color: AppColors.text,
                      ),
                    ),
                    title: Obx(
                      () => Text(
                        controller.room.value.isLocked == true
                            ? 'Unlock Chat'
                            : 'Lock Chat',
                        style: const TextStyle(
                          color: AppColors.text,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    onTap: controller.toggleLock,
                    trailing: Obx(
                      () => Switch(
                        value: controller.room.value.isLocked == true,
                        onChanged: (val) => controller.toggleLock(),
                        activeColor: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
