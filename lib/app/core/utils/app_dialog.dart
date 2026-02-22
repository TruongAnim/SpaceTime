import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../values/app_colors.dart';

class AppDialog {
  static void show({
    required String title,
    String? middleText,
    Widget? content,
    String? textConfirm,
    String? textCancel,
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
    Color? buttonColor,
    Color? confirmTextColor,
    Color? cancelTextColor,
  }) {
    Get.dialog(
      Dialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.text,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              if (middleText != null || content != null)
                const SizedBox(height: 16),
              if (middleText != null)
                Text(
                  middleText,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 16,
                  ),
                  textAlign: TextAlign.center,
                ),
              ?content,
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (textCancel != null)
                    Expanded(
                      child: TextButton(
                        onPressed: onCancel ?? () => Get.back(),
                        style: TextButton.styleFrom(
                          foregroundColor:
                              cancelTextColor ?? AppColors.textSecondary,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: Text(
                          textCancel,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  if (textCancel != null && onConfirm != null)
                    const SizedBox(width: 12),
                  if (onConfirm != null)
                    Expanded(
                      child: ElevatedButton(
                        onPressed: onConfirm,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: buttonColor ?? AppColors.primary,
                          foregroundColor: confirmTextColor ?? Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          textConfirm ?? 'OK',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
