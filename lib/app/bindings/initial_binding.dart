import 'package:get/get.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/user_repository.dart';
import '../data/repositories/chat_repository.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<AuthRepository>(AuthRepositoryImpl());
    Get.put<UserRepository>(UserRepositoryImpl());
    Get.put<ChatRepository>(ChatRepositoryImpl());
  }
}
