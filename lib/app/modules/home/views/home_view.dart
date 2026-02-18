import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/home_controller.dart';
import '../../../data/models/chat_room_model.dart';
import '../../../core/values/app_colors.dart';
import '../../common/widgets/custom_network_image.dart';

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
            padding: const EdgeInsets.only(right: 16.0),
            child: GestureDetector(
              onTap: () => Get.toNamed(Routes.PROFILE),
              child: Obx(() {
                final user = controller.user.value;
                return CustomNetworkImage(
                  imageUrl: user?.photoURL,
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
      body: Obx(
        () => ListView.builder(
          itemCount: controller.chatRooms.length,
          itemBuilder: (context, index) {
            final room = controller.chatRooms[index];
            return ChatRoomItem(
              room: room,
              onTap: () => controller.openChat(room.id!),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: controller.startNewChat,
        child: const Icon(Icons.edit),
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
    return ListTile(
      leading: CustomNetworkImage(
        imageUrl: room.thumb,
        width: 48,
        height: 48,
        shape: BoxShape.circle,
        backgroundColor: AppColors.primary.withValues(alpha: 0.2),
        errorWidget: Icon(Icons.person, color: AppColors.primary),
      ),
      title: Text(
        room.name ?? 'Chat Room ${room.id!.substring(0, 4)}...',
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
