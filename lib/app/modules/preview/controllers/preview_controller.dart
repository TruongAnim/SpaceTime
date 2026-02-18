import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';

import '../../common/controllers/file_download_controller.dart';

import '../../../data/models/message_model.dart';

class PreviewController extends GetxController {
  late MessageModel message;
  VideoPlayerController? videoPlayerController;
  ChewieController? chewieController;
  RxBool isVideoInitialized = false.obs;

  @override
  void onInit() {
    super.onInit();
    message = Get.arguments as MessageModel;
    if (message.type == MessageType.video) {
      _initializeVideoPlayer();
    }
  }

  @override
  void onClose() {
    videoPlayerController?.dispose();
    chewieController?.dispose();
    super.onClose();
  }

  Future<void> _initializeVideoPlayer() async {
    if (message.content != null) {
      videoPlayerController = VideoPlayerController.networkUrl(
        Uri.parse(message.content!),
      );
      await videoPlayerController!.initialize();
      chewieController = ChewieController(
        videoPlayerController: videoPlayerController!,
        autoPlay: true,
        looping: false,
        aspectRatio: videoPlayerController!.value.aspectRatio,
        errorBuilder: (context, errorMessage) {
          return Center(
            child: Text(
              errorMessage,
              style: const TextStyle(color: Colors.white),
            ),
          );
        },
      );
      isVideoInitialized.value = true;
    }
  }

  Future<void> saveFile() async {
    if (message.content == null) return;

    final fileDownloadController = Get.find<FileDownloadController>();

    await fileDownloadController.downloadFile(
      message.content!,
      message.fileName ?? 'file_${DateTime.now().millisecondsSinceEpoch}',
    );
  }
}
