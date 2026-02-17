import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

abstract class FileRepository {
  Future<String?> uploadFile(File file, String path);
}

class FileRepositoryImpl implements FileRepository {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  static const int _maxFileSize = 1024 * 1024; // 1MB

  @override
  Future<String?> uploadFile(File file, String path) async {
    int fileSize = await file.length();

    if (fileSize >= _maxFileSize) {
      throw Exception('File too large. Please upload files smaller than 1MB.');
    }

    try {
      final ref = _storage.ref().child(path);
      final uploadTask = ref.putFile(file);
      final snapshot = await uploadTask.whenComplete(() => {});
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      rethrow;
    }
  }
}
