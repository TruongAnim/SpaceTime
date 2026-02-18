import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:chewie/chewie.dart';

import '../../../core/values/app_colors.dart';
import '../../../data/models/message_model.dart';
import '../controllers/preview_controller.dart';
import '../../../core/utils/app_utils.dart'; // For formatting size

class PreviewView extends GetView<PreviewController> {
  const PreviewView({super.key});

  @override
  Widget build(BuildContext context) {
    // Access message via controller or arguments if controller not fully ready (but binding handles it)
    // Actually better to use Obx inside controller if message could change (unlikely here)
    // Or just access controller.message

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.download, color: Colors.white),
            onPressed: controller.saveFile,
          ),
        ],
      ),
      extendBodyBehindAppBar: true,
      body: Center(child: _buildBody()),
    );
  }

  Widget _buildBody() {
    final message = controller.message;

    if (message.type == MessageType.image) {
      return InteractiveViewer(
        minScale: 0.5,
        maxScale: 4.0,
        child: Image.network(
          message.content!,
          fit: BoxFit.contain,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return const CircularProgressIndicator(color: Colors.white);
          },
          errorBuilder: (context, error, stackTrace) =>
              const Icon(Icons.broken_image, color: Colors.white, size: 64),
        ),
      );
    } else if (message.type == MessageType.video) {
      return Obx(() {
        if (controller.isVideoInitialized.value &&
            controller.chewieController != null) {
          return AspectRatio(
            aspectRatio: controller.videoPlayerController!.value.aspectRatio,
            child: Chewie(controller: controller.chewieController!),
          );
        } else {
          return const CircularProgressIndicator(color: Colors.white);
        }
      });
    } else {
      // Fallback for file
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            AppUtil.getFileIcon(message.fileName ?? ''),
            size: 100,
            color: Colors.white,
          ),
          const SizedBox(height: 16),
          Text(
            message.fileName ?? 'Unknown file',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppUtil.formatSize(message.fileSize ?? 0),
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: () => controller.saveFile(),
            icon: const Icon(Icons.download),
            label: const Text('Download to Device'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      );
    }
  }
}
