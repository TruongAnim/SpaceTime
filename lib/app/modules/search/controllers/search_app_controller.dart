import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/user_model.dart';
import '../../../data/models/chat_room_model.dart';
import '../../../data/repositories/user_repository.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/chat_repository.dart';
import '../../../routes/app_pages.dart';

class SearchAppController extends GetxController {
  final UserRepository _userRepository = Get.find<UserRepository>();
  final AuthRepository _authRepository = Get.find<AuthRepository>();
  final ChatRepository _chatRepository = Get.find<ChatRepository>();

  final searchController = TextEditingController();
  final RxList<UserModel> allUsers = <UserModel>[].obs;
  final RxList<UserModel> filteredUsers = <UserModel>[].obs;
  final isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    _loadUsers();
    searchController.addListener(_onSearchChanged);
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  void _onSearchChanged() {
    final query = searchController.text.toLowerCase();
    final currentUid = _authRepository.currentUser?.uid;

    if (allUsers.isEmpty) return;

    final users = allUsers.where((user) {
      if (user.uid == null || user.uid == currentUid) return false;
      if (query.isEmpty) return true;
      final name = (user.name ?? '').toLowerCase();
      final email = (user.email ?? '').toLowerCase();
      return name.contains(query) || email.contains(query);
    }).toList();

    filteredUsers.assignAll(users);
  }

  Future<void> _loadUsers() async {
    try {
      isLoading.value = true;
      _userRepository.getAllUsers().listen((users) {
        allUsers.assignAll(users);
        _onSearchChanged();
        isLoading.value = false;
      });
    } catch (e) {
      // ignore: avoid_print
      print('Error loading users: $e');
      isLoading.value = false;
    }
  }

  Future<void> onUserTap(UserModel user) async {
    final currentUser = _authRepository.currentUser;
    if (currentUser == null || user.uid == null) return;

    final otherUserId = user.uid!;
    final currentUserId = currentUser.uid;
    // Sort UIDs to ensure the same room ID
    final List<String> userIds = [currentUserId, otherUserId]..sort();
    final String chatRoomId = userIds.join('_');

    // Check if room exists
    final existingRoom = await _chatRepository.getChatRoomById(chatRoomId);

    if (existingRoom == null) {
      // Create new room if it doesn't exist
      final newRoom = ChatRoomModel(
        id: chatRoomId,
        users: userIds,
        lastMessage: '',
        lastMessageTime: DateTime.now(),
        unreadCount: {for (var uid in userIds) uid: 0},
        targetUserId: otherUserId,
        name: user.name ?? 'Chat',
        thumb: user.photoUrl,
      );
      await _chatRepository.createChatRoom(newRoom);
    }

    Get.toNamed(Routes.CHAT, arguments: chatRoomId);
  }
}
