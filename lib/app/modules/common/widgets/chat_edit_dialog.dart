import 'package:flutter/material.dart';
import 'package:get/get.dart';

void showChatEditDialog({
  required String initialText,
  required VoidCallback onCancel,
  required Function(String) onUpdate,
}) {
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
            onCancel();
          },
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () {
            final newContent = editController.text.trim();
            onUpdate(newContent);
            Get.back();
          },
          child: const Text('Update'),
        ),
      ],
    ),
  );
}
