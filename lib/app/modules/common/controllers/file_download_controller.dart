import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class FileDownloadController extends GetxController {
  var isDownloading = false.obs;
  var downloadProgress = 0.0.obs;
  var fileName = ''.obs;

  CancelToken? _cancelToken;

  Future<void> downloadFile(String url, String name) async {
    try {
      // Permission Handling
      var status = await Permission.storage.request();
      if (status.isPermanentlyDenied) {
        openAppSettings();
        return;
      }

      isDownloading.value = true;
      downloadProgress.value = 0.0;
      fileName.value = name;
      _cancelToken = CancelToken();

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
        String savePath = '${directory.path}/$name';

        await Dio().download(
          url,
          savePath,
          cancelToken: _cancelToken,
          onReceiveProgress: (received, total) {
            if (total != -1) {
              downloadProgress.value = received / total;
            }
          },
        );

        Get.snackbar(
          'Success',
          'File saved to $savePath',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      if (CancelToken.isCancel(e as dynamic)) {
        Get.snackbar(
          'Cancelled',
          'Download cancelled',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          'Error',
          'Failed to download file: $e',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } finally {
      isDownloading.value = false;
      downloadProgress.value = 0.0;
      fileName.value = '';
      _cancelToken = null;
    }
  }

  void cancelDownload() {
    if (isDownloading.value && _cancelToken != null) {
      _cancelToken!.cancel();
    }
  }
}
