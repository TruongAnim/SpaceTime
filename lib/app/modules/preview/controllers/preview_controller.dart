import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';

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

    var status = await Permission.storage.request();
    if (status.isPermanentlyDenied) {
      openAppSettings();
      return;
    }

    // Android 13+ (Upside Down Cake) uses readMediaImages/Video/Audio etc.
    // However, permission_handler handles basic storage request usually.
    // For specific Android versions, we might need manageExternalStorage or similar if targeting broad access.
    // But for saving files to Downloads, we might not need dangerous permissions on some modern Android versions if using MediaStore API or specific public directories.
    // Let's stick to standard flow:

    // Attempt download
    try {
      Directory? directory;
      if (Platform.isAndroid) {
        directory = Directory('/storage/emulated/0/Download');
        if (!await directory.exists()) {
          directory = await getExternalStorageDirectory();
        }
      } else {
        directory = await getApplicationDocumentsDirectory();
      }

      if (directory != null) {
        String fileName =
            message.fileName ?? 'file_${DateTime.now().millisecondsSinceEpoch}';
        // Add extension if missing and we know it?
        // Actually message.fileName should have it.

        String savePath = '${directory.path}/$fileName';

        await Dio().download(message.content!, savePath);

        Get.snackbar(
          'Success',
          'File saved to $savePath',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to save file: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }
}
