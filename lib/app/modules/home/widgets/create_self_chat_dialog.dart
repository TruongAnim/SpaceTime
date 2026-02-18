import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../../common/controllers/file_upload_controller.dart';
import '../../common/widgets/custom_network_image.dart';
import '../../../core/values/app_colors.dart';

class CreateSelfChatDialog extends StatelessWidget {
  final Function(String name, String? thumb) onCreate;

  const CreateSelfChatDialog({super.key, required this.onCreate});

  @override
  Widget build(BuildContext context) {
    final TextEditingController nameController = TextEditingController();
    final RxString selectedImageUrl = ''.obs;
    final FileUploadController fileUploadController =
        Get.find<FileUploadController>();

    return AlertDialog(
      title: const Text(
        "Create Self Chat",
        style: TextStyle(color: AppColors.text),
      ),
      backgroundColor: AppColors.surface,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () async {
              final ImagePicker picker = ImagePicker();
              final XFile? image = await picker.pickImage(
                source: ImageSource.gallery,
              );

              if (image != null) {
                final File file = File(image.path);
                String path =
                    'chat_rooms_thumbs/${DateTime.now().millisecondsSinceEpoch}_${image.name}';
                String? downloadUrl = await fileUploadController.uploadFile(
                  file,
                  path,
                );
                if (downloadUrl != null) {
                  selectedImageUrl.value = downloadUrl;
                }
              }
            },
            child: Obx(() {
              if (fileUploadController.isUploading.value) {
                return Container(
                  width: 80,
                  height: 80,
                  decoration: const BoxDecoration(
                    color: AppColors.inputBackground,
                    shape: BoxShape.circle,
                  ),
                  child: const Center(child: CircularProgressIndicator()),
                );
              }

              if (selectedImageUrl.value.isNotEmpty) {
                return CustomNetworkImage(
                  imageUrl: selectedImageUrl.value,
                  width: 80,
                  height: 80,
                  shape: BoxShape.circle,
                  fit: BoxFit.cover,
                );
              }
              return Container(
                width: 80,
                height: 80,
                decoration: const BoxDecoration(
                  color: AppColors.inputBackground,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.camera_alt,
                  color: AppColors.textSecondary,
                  size: 30,
                ),
              );
            }),
          ),
          const SizedBox(height: 16),
          TextField(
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
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: const Text(
            'Cancel',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
          onPressed: () {
            if (nameController.text.trim().isEmpty) {
              Get.snackbar("Error", "Please enter a name");
              return;
            }
            onCreate(nameController.text.trim(), selectedImageUrl.value);
            Get.back();
          },
          child: const Text('Create', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}
