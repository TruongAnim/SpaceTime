import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/world_chat_controller.dart';
import '../../../data/models/world_chat_message_model.dart';
import '../../../data/models/message_model.dart';
import '../../../core/values/app_colors.dart';
import 'package:intl/intl.dart';
import '../../../core/utils/app_utils.dart';
import '../../../routes/app_pages.dart';
import '../../common/widgets/custom_network_image.dart';

class WorldChatView extends GetView<WorldChatController> {
  const WorldChatView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.public, color: AppColors.primary),
            SizedBox(width: 8),
            Text('World Chat'),
          ],
        ),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.text,
      ),
      body: Column(
        children: [
          Expanded(
            child: Obx(() {
              final selectedMsgId = controller.selectedMessage.value?.id;

              return ListView.builder(
                reverse: true,
                itemCount: controller.messages.length,
                itemBuilder: (context, index) {
                  final message = controller.messages[index];
                  final isMe = message.senderId == controller.currentUserId;
                  final isSelected = selectedMsgId == message.id;

                  return GestureDetector(
                    onLongPress: () =>
                        controller.toggleMessageSelection(message),
                    child: Container(
                      color: isSelected
                          ? AppColors.primary.withValues(alpha: 0.2)
                          : Colors.transparent,
                      child: WorldChatMessageBubble(
                        message: message,
                        isMe: isMe,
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
      color: AppColors.surface,
      child: SafeArea(
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.attach_file, color: AppColors.primary),
              onPressed: controller.pickFile,
            ),
            IconButton(
              icon: const Icon(Icons.image, color: AppColors.primary),
              onPressed: controller.pickImage,
            ),
            Expanded(
              child: TextField(
                controller: controller.textController,
                style: const TextStyle(color: AppColors.text),
                keyboardType: TextInputType.multiline,
                maxLines: 5,
                minLines: 1,
                textInputAction: TextInputAction.newline,
                decoration: InputDecoration(
                  hintText: 'Type a message...',
                  hintStyle: const TextStyle(color: AppColors.textSecondary),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: AppColors.inputBackground,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                ),
                onSubmitted: (val) => controller.sendMessage(content: val),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.send, color: AppColors.primary),
              onPressed: () => controller.sendMessage(
                content: controller.textController.text,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionMenu(BuildContext context) {
    final msg = controller.selectedMessage.value;
    if (msg == null) return const SizedBox.shrink();

    final isMe = msg.senderId == controller.currentUserId;
    final isText = msg.type == null || msg.type == MessageType.text;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      color: AppColors.surface,
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            if (isText)
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.copy, color: AppColors.primary),
                    onPressed: () => controller.copySelectedMessage(),
                    tooltip: 'Copy',
                  ),
                  const Text(
                    'Copy',
                    style: TextStyle(fontSize: 10, color: AppColors.primary),
                  ),
                ],
              ),
            if (isMe) ...[
              if (isText)
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: AppColors.primary),
                      onPressed: () {
                        _showEditDialog(context, msg.content ?? '');
                      },
                      tooltip: 'Edit',
                    ),
                    const Text(
                      'Edit',
                      style: TextStyle(fontSize: 10, color: AppColors.primary),
                    ),
                  ],
                ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => controller.deleteSelectedMessage(),
                    tooltip: 'Delete',
                  ),
                  const Text(
                    'Delete',
                    style: TextStyle(fontSize: 10, color: Colors.red),
                  ),
                ],
              ),
            ],
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.close, color: AppColors.textSecondary),
                  onPressed: () => controller.unselectMessage(),
                  tooltip: 'Close',
                ),
                const Text(
                  'Close',
                  style: TextStyle(
                    fontSize: 10,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showEditDialog(BuildContext context, String initialText) {
    final TextEditingController editController = TextEditingController(
      text: initialText,
    );

    Get.dialog(
      AlertDialog(
        title: const Text('Edit Message'),
        content: TextField(
          controller: editController,
          decoration: const InputDecoration(hintText: 'Enter new message'),
          autofocus: true,
          maxLines: null,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
              controller.unselectMessage();
            },
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final newContent = editController.text.trim();
              if (newContent.isNotEmpty) {
                await controller.updateSelectedMessage(newContent);
              } else {
                controller.unselectMessage();
              }
              Get.back();
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }
}

class WorldChatMessageBubble extends StatelessWidget {
  final WorldChatMessageModel message;
  final bool isMe;

  const WorldChatMessageBubble({
    super.key,
    required this.message,
    required this.isMe,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.8,
        ),
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: isMe
              ? MainAxisAlignment.end
              : MainAxisAlignment.start,
          children: [
            if (!isMe) ...[
              CustomNetworkImage(
                imageUrl: message.senderAvatar,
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
              child: Column(
                crossAxisAlignment: isMe
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  if (!isMe)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2, left: 4),
                      child: Text(
                        message.senderName ?? 'Người dùng Ẩn danh',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 14,
                    ),
                    decoration: BoxDecoration(
                      color: isMe
                          ? AppColors.chatBubbleMe
                          : AppColors.chatBubbleOther,
                      borderRadius: BorderRadius.circular(16).copyWith(
                        bottomRight: isMe
                            ? Radius.zero
                            : const Radius.circular(16),
                        bottomLeft: !isMe
                            ? Radius.zero
                            : const Radius.circular(16),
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
                              color: isMe
                                  ? Colors.white.withOpacity(0.7)
                                  : AppColors.text.withValues(alpha: 0.6),
                              fontSize: 10,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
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
      return DateFormat('dd/MM/yy HH:mm').format(time);
    }
  }

  Widget _buildContent(BuildContext context) {
    if (message.type == null || message.type == MessageType.text) {
      return Text(
        message.content ?? '',
        style: TextStyle(color: isMe ? Colors.white : AppColors.text),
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
          color: isMe
              ? Colors.white.withOpacity(0.2)
              : AppColors.background.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              message.type == MessageType.video
                  ? Icons.play_circle_fill
                  : AppUtil.getFileIcon(message.fileName ?? ''),
              color: isMe ? Colors.white : AppColors.text,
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
                    style: TextStyle(
                      color: isMe ? Colors.white : AppColors.text,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (message.fileSize != null)
                    Text(
                      AppUtil.formatSize(message.fileSize!),
                      style: TextStyle(
                        color: isMe
                            ? Colors.white.withOpacity(0.7)
                            : AppColors.text.withValues(alpha: 0.7),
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

    // Reuse PREVIEW route but pass a standard MessageModel because PREVIEW might expect MessageModel or maybe something else.
    // Wait, let's see PREVIEW route expectations. If it expects MessageModel, I need to adapt or just avoid using it if it crashes.
    // I can map it to Map or just bypass if it's too risky. Let's see what PREVIEW expects.
    return GestureDetector(
      onTap: () {
        MessageModel previewMsg = MessageModel(
          content: message.content,
          type: message.type,
          fileName: message.fileName,
          fileSize: message.fileSize,
        );
        Get.toNamed(Routes.PREVIEW, arguments: previewMsg);
      },
      child: contentWidget,
    );
  }
}
