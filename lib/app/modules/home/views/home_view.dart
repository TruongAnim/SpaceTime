import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/home_controller.dart';
import '../../../data/models/chat_room_model.dart';
import '../../../core/values/app_colors.dart';
import '../../common/widgets/custom_network_image.dart';
import '../../common/widgets/file_upload_overlay.dart';

import '../../../data/models/user_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/user_repository.dart';

import '../../../routes/app_pages.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Chats',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
        ),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.text,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 10.0,
              horizontal: 8.0,
            ),
            child: OutlinedButton.icon(
              onPressed: () => Get.toNamed(Routes.WORLD_CHAT),
              icon: const Icon(
                Icons.public,
                color: AppColors.primary,
                size: 20,
              ),
              label: const Text(
                'World Chat',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.primary, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: GestureDetector(
              onTap: () => Get.toNamed(Routes.PROFILE),
              child: Obx(() {
                final user = controller.userModel.value;
                return CustomNetworkImage(
                  imageUrl: user?.photoUrl,
                  width: 36,
                  height: 36,
                  shape: BoxShape.circle,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.2),
                  errorWidget: Icon(
                    Icons.person,
                    size: 20,
                    color: AppColors.primary,
                  ),
                );
              }),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          Obx(() {
            final List<ChatRoomModel> currentList;
            if (controller.selectedIndex.value == 0) {
              currentList = controller.multiUserRooms;
            } else if (controller.selectedIndex.value == 1) {
              currentList = controller.selfChatRooms;
            } else {
              currentList = controller.lockedRooms;
            }

            if (currentList.isEmpty) {
              String message;
              if (controller.selectedIndex.value == 0) {
                message = 'No conversations yet';
              } else if (controller.selectedIndex.value == 1) {
                message = 'No self-chat yet';
              } else {
                message = 'No locked chats';
              }

              return Center(
                child: Text(
                  message,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              );
            }

            return ListView.builder(
              itemCount: currentList.length,
              itemBuilder: (context, index) {
                final room = currentList[index];
                return ChatRoomItem(
                  room: room,
                  onTap: () => controller.openChat(room.id!),
                );
              },
            );
          }),
          const FileUploadOverlay(),
        ],
      ),
      bottomNavigationBar: Obx(
        () => BottomNavigationBar(
          currentIndex: controller.selectedIndex.value,
          onTap: controller.changeTab,
          backgroundColor: AppColors.surface,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.textSecondary,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.chat),
              label: 'Conversations',
            ),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Myself'),
            BottomNavigationBarItem(icon: Icon(Icons.lock), label: 'Locked'),
          ],
        ),
      ),
      floatingActionButton: Obx(
        () => controller.selectedIndex.value != 2
            ? FloatingActionButton(
                onPressed: controller.startNewChat,
                child: const Icon(Icons.edit, color: AppColors.text),
              )
            : const SizedBox.shrink(),
      ),
    );
  }
}

class ChatRoomItem extends StatelessWidget {
  final ChatRoomModel room;
  final VoidCallback onTap;

  const ChatRoomItem({super.key, required this.room, required this.onTap});

  @override
  Widget build(BuildContext context) {
    if (room.name != null && room.thumb != null) {
      return _buildItem(context, room.name!, room.thumb);
    }

    final AuthRepository authRepo = Get.find<AuthRepository>();
    final currentUid = authRepo.currentUser?.uid ?? '';
    final users = room.users ?? [];
    final otherUid = users.firstWhere(
      (id) => id != currentUid,
      orElse: () => currentUid,
    );

    return StreamBuilder<UserModel?>(
      stream: Get.find<UserRepository>().getUserStream(otherUid),
      builder: (context, snapshot) {
        final otherUser = snapshot.data;
        final name =
            room.name ??
            otherUser?.name ??
            (room.id != null && room.id!.length >= 4
                ? 'Chat Room ${room.id!.substring(0, 4)}...'
                : 'Chat Room');
        final thumb = room.thumb ?? otherUser?.photoUrl;
        return _buildItem(context, name, thumb);
      },
    );
  }

  Widget _buildItem(BuildContext context, String name, String? thumb) {
    return ListTile(
      leading: CustomNetworkImage(
        imageUrl: thumb,
        width: 48,
        height: 48,
        shape: BoxShape.circle,
        backgroundColor: AppColors.primary.withValues(alpha: 0.2),
        errorWidget: const Icon(Icons.person, color: AppColors.primary),
      ),
      title: Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text(
        room.lastMessage ?? 'No messages yet',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontWeight:
              (room.unreadCount != null && room.unreadCount!.values.isNotEmpty)
              ? FontWeight.bold
              : FontWeight.normal,
        ),
      ),
      trailing: room.lastMessageTime != null
          ? Text(DateFormat('HH:mm').format(room.lastMessageTime!))
          : null,
      onTap: onTap,
    );
  }
}
