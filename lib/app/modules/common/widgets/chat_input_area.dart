import 'package:flutter/material.dart';
import '../../../core/values/app_colors.dart';

class ChatInputArea extends StatelessWidget {
  final TextEditingController textController;
  final VoidCallback onPickFile;
  final VoidCallback onPickImage;
  final VoidCallback onSendMessage;

  const ChatInputArea({
    super.key,
    required this.textController,
    required this.onPickFile,
    required this.onPickImage,
    required this.onSendMessage,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
      color: AppColors.surface,
      child: SafeArea(
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.attach_file, color: AppColors.primary),
              onPressed: onPickFile,
            ),
            IconButton(
              icon: const Icon(Icons.image, color: AppColors.primary),
              onPressed: onPickImage,
            ),
            Expanded(
              child: TextField(
                controller: textController,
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
                onSubmitted: (_) => onSendMessage(),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.send, color: AppColors.primary),
              onPressed: onSendMessage,
            ),
          ],
        ),
      ),
    );
  }
}
