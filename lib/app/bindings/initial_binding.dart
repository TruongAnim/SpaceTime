import 'package:get/get.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/user_repository.dart';
import '../data/repositories/chat_repository.dart';
import '../data/repositories/world_chat_repository.dart';
import '../data/repositories/file_repository.dart';
import '../modules/common/controllers/file_upload_controller.dart';
import '../modules/common/controllers/file_download_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<AuthRepository>(AuthRepositoryImpl());
    Get.put<UserRepository>(UserRepositoryImpl());
    Get.put<ChatRepository>(ChatRepositoryImpl());
    Get.put<WorldChatRepository>(WorldChatRepositoryImpl());
    Get.put<FileRepository>(FileRepositoryImpl());
    Get.put<FileUploadController>(FileUploadController());
    Get.put<FileDownloadController>(FileDownloadController());
  }
}
