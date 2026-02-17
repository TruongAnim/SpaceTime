import 'dart:io';
import 'dart:async';
import 'package:get/get.dart';
import '../../../data/repositories/file_repository.dart';

class FileUploadController extends GetxController {
  final FileRepository _fileRepository = Get.find<FileRepository>();

  var isUploading = false.obs;
  var uploadProgress = 0.0.obs; // Placeholder if we want progress
  var fileName = ''.obs;

  Completer<void>? _cancelCompleter;

  Future<String?> uploadFile(File file, String path) async {
    try {
      isUploading.value = true;
      fileName.value = file.path.split(Platform.pathSeparator).last;
      _cancelCompleter = Completer<void>();

      // Race the upload against the cancellation
      // We don't actually cancel the repository upload (as per requirements),
      // we just stop waiting for it.
      final result = await Future.any([
        _fileRepository.uploadFile(file, path),
        _cancelCompleter!.future.then((_) => null),
      ]);

      return result;
    } catch (e) {
      // If we cancelled, we might have completed with null, so this catch
      // might be catching repository errors.
      // If cancellation happened, we just return null.
      if (_cancelCompleter != null && _cancelCompleter!.isCompleted) {
        return null;
      }

      Get.snackbar('Upload Failed', e.toString());
      return null;
    } finally {
      isUploading.value = false;
      fileName.value = '';
      _cancelCompleter = null;
    }
  }

  void cancelUpload() {
    if (isUploading.value &&
        _cancelCompleter != null &&
        !_cancelCompleter!.isCompleted) {
      _cancelCompleter!.complete();
    }
  }
}
