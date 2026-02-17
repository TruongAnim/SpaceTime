import 'dart:io';
import 'package:get/get.dart';
import '../../../data/repositories/file_repository.dart';

class FileUploadController extends GetxController {
  final FileRepository _fileRepository = Get.find<FileRepository>();

  var isUploading = false.obs;
  var uploadProgress = 0.0.obs; // Placeholder if we want progress

  // You could track which file is uploading if concurrent uploads were needed
  // For now simple global "is uploading" state

  Future<String?> uploadFile(File file, String path) async {
    try {
      isUploading.value = true;
      // Reset progress or set simple loading

      final downloadUrl = await _fileRepository.uploadFile(file, path);
      return downloadUrl;
    } catch (e) {
      Get.snackbar('Upload Failed', e.toString());
      return null;
    } finally {
      isUploading.value = false;
    }
  }
}
