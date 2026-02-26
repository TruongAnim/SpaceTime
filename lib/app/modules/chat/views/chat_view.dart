import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/chat_controller.dart';
import '../../../data/models/message_model.dart';
import '../../../core/values/app_colors.dart';
import 'package:intl/intl.dart';
import '../../../core/utils/app_utils.dart';
import '../../../routes/app_pages.dart';
import '../../common/widgets/custom_network_image.dart';
import '../../common/widgets/chat_input_area.dart';
import '../../common/widgets/chat_action_menu.dart';
import '../../common/widgets/chat_edit_dialog.dart';

class ChatView extends GetView<ChatController> {
  const ChatView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Obx(() {
          final room = controller.chatRoom.value;
          final otherUser = controller.otherUser.value;

          final thumb = room?.thumb ?? otherUser?.photoUrl;
          final name = room?.name ?? otherUser?.name ?? 'Chat';

          return Row(
            children: [
              if (thumb != null)
                Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: CustomNetworkImage(
                    imageUrl: thumb,
                    width: 32,
                    height: 32,
                    shape: BoxShape.circle,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.2),
                    errorWidget:
                        const SizedBox.shrink(), // Don't show error icon in title if fails
                  ),
                ),
              SizedBox(
                width: Get.width * 0.5,
                child: Text(
                  name,
                  style: Theme.of(context).textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          );
        }),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.text,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              if (controller.chatRoom.value != null) {
                Get.toNamed(
                  Routes.CHAT_INFO,
                  arguments: controller.chatRoom.value!,
                );
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Obx(() {
              // Read these outside itemBuilder so Obx tracks their changes!
              final room = controller.chatRoom.value;
              final otherUser = controller.otherUser.value;
              final selectedMsgId = controller.selectedMessage.value?.id;

              return ListView.builder(
                reverse: true,
                itemCount: controller.messages.length,
                itemBuilder: (context, index) {
                  final message = controller.messages[index];
                  final isMe = message.senderId == controller.currentUserId;
                  final avatarUrl = room?.thumb ?? otherUser?.photoUrl;
                  final isSelected = selectedMsgId == message.id;

                  return GestureDetector(
                    onLongPress: () =>
                        controller.toggleMessageSelection(message),
                    child: Container(
                      color: isSelected
                          ? AppColors.primary.withValues(alpha: 0.2)
                          : Colors.transparent,
                      child: MessageBubble(
                        message: message,
                        isMe: isMe,
                        avatarUrl: avatarUrl,
                      ),
                    ),
                  );
                },
              );
            }),
          ),
          Obx(
            () => controller.selectedMessage.value != null
                ? _buildActionMenu(context)
                : _buildInputArea(context),
          ),
        ],
      ),
    );
  }

  Widget _buildInputArea(BuildContext context) {
    return ChatInputArea(
      textController: controller.textController,
      onPickFile: controller.pickFile,
      onPickImage: controller.pickImage,
      onSendMessage: () =>
          controller.sendMessage(content: controller.textController.text),
    );
  }

  Widget _buildActionMenu(BuildContext context) {
    final msg = controller.selectedMessage.value;
    if (msg == null) return const SizedBox.shrink();

    final isMe = msg.senderId == controller.currentUserId;
    final isText = msg.type == null || msg.type == MessageType.text;

    return ChatActionMenu(
      isMe: isMe,
      isText: isText,
      onCopy: controller.copySelectedMessage,
      onEdit: () {
        showChatEditDialog(
          initialText: msg.content ?? '',
          onCancel: controller.unselectMessage,
          onUpdate: (newContent) async {
            if (newContent.isNotEmpty) {
              await controller.updateSelectedMessage(newContent);
            } else {
              controller.unselectMessage();
            }
          },
        );
      },
      onDelete: controller.deleteSelectedMessage,
      onClose: controller.unselectMessage,
    );
  }
}

class MessageBubble extends StatelessWidget {
  final MessageModel message;
  final bool isMe;
  final String? avatarUrl;

  const MessageBubble({
    super.key,
    required this.message,
    required this.isMe,
    this.avatarUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.8,
        ),
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: isMe
              ? MainAxisAlignment.end
              : MainAxisAlignment.start,
          children: [
            if (!isMe) ...[
              CustomNetworkImage(
                imageUrl: avatarUrl,
                width: 32,
                height: 32,
                shape: BoxShape.circle,
                backgroundColor: AppColors.primary.withValues(alpha: 0.2),
                errorWidget: const Icon(
                  Icons.person,
                  size: 20,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 14,
                ),
                decoration: BoxDecoration(
                  color: isMe
                      ? AppColors.chatBubbleMe
                      : AppColors.chatBubbleOther,
                  borderRadius: BorderRadius.circular(16).copyWith(
                    bottomRight: isMe ? Radius.zero : const Radius.circular(16),
                    bottomLeft: !isMe ? Radius.zero : const Radius.circular(16),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildContent(context),
                    const SizedBox(height: 4),
                    if (message.createdAt != null)
                      Text(
                        _formatTime(message.createdAt!),
                        style: TextStyle(
                          color: AppColors.text.withValues(alpha: 0.6),
                          fontSize: 10,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime time) {
    if (time.day == DateTime.now().day &&
        time.month == DateTime.now().month &&
        time.year == DateTime.now().year) {
      return DateFormat('HH:mm').format(time);
    } else {
      return DateFormat('dd/MM/yy').format(time);
    }
  }

  Widget _buildContent(BuildContext context) {
    if (message.type == null || message.type == MessageType.text) {
      return Text(
        message.content ?? '',
        style: const TextStyle(color: AppColors.text),
      );
    }

    Widget contentWidget;
    if (message.type == MessageType.image) {
      contentWidget = Stack(
        children: [
          CustomNetworkImage(
            imageUrl: message.content,
            width: 200,
            height: 200,
            borderRadius: 8,
            fit: BoxFit.cover,
            errorIcon: Icons.broken_image,
          ),
          if (message.fileSize != null)
            Positioned(
              bottom: 4,
              right: 4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  AppUtil.formatSize(message.fileSize!),
                  style: const TextStyle(color: Colors.white, fontSize: 10),
                ),
              ),
            ),
        ],
      );
    } else {
      // Audio, Video, File
      contentWidget = Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.background.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              message.type == MessageType.video
                  ? Icons.play_circle_fill
                  : AppUtil.getFileIcon(message.fileName ?? ''),
              color: AppColors.text,
              size: 32,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message.fileName ??
                        (message.type == MessageType.video
                            ? 'Video'
                            : 'Unknown file'),
                    style: const TextStyle(
                      color: AppColors.text,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (message.fileSize != null)
                    Text(
                      AppUtil.formatSize(message.fileSize!),
                      style: TextStyle(
                        color: AppColors.text.withValues(alpha: 0.7),
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return GestureDetector(
      onTap: () {
        Get.toNamed(Routes.PREVIEW, arguments: message);
      },
      child: contentWidget,
    );
  }
}
