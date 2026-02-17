import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/home_controller.dart';
import '../../../data/models/chat_room_model.dart';
import '../../../core/values/app_colors.dart';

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
                return CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.primary.withOpacity(0.2),
                  backgroundImage:
                      (user?.photoURL != null && user!.photoURL!.isNotEmpty)
                      ? NetworkImage(user!.photoURL!)
                      : null,
                  child: (user?.photoURL == null || user!.photoURL!.isEmpty)
                      ? Icon(Icons.person, size: 20, color: AppColors.primary)
                      : null,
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
      leading: const CircleAvatar(child: Icon(Icons.person)),
      title: Text('Chat Room ${room.id!.substring(0, 4)}...'),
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
