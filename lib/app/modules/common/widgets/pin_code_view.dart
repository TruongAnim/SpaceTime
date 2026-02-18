import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/values/app_colors.dart';

class PinCodeView extends StatefulWidget {
  final VoidCallback onSuccess;

  const PinCodeView({super.key, required this.onSuccess});

  @override
  State<PinCodeView> createState() => _PinCodeViewState();
}

class _PinCodeViewState extends State<PinCodeView> {
  String currentPin = '';
  // Default PIN is 1111 for now
  final String correctPin = '1111';
  DateTime? lastErrorTime;

  void _onDigitPress(String digit) {
    if (lastErrorTime != null &&
        DateTime.now().difference(lastErrorTime!).inSeconds < 2) {
      return;
    }

    if (currentPin.length < 4) {
      setState(() {
        currentPin += digit;
      });
      if (currentPin.length == 4) {
        _checkPin();
      }
    }
  }

  void _onDelete() {
    if (currentPin.isNotEmpty) {
      setState(() {
        currentPin = currentPin.substring(0, currentPin.length - 1);
      });
    }
  }

  void _checkPin() {
    if (currentPin == correctPin) {
      widget.onSuccess();
    } else {
      lastErrorTime = DateTime.now();
      Get.snackbar(
        'Error',
        'Incorrect PIN',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 1),
      );
      setState(() {
        currentPin = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Enter PIN'),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.text,
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // PIN Display
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(4, (index) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 8),
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: index < currentPin.length
                      ? AppColors.primary
                      : AppColors.textSecondary.withValues(alpha: 0.2),
                ),
              );
            }),
          ),
          const SizedBox(height: 50),
          // Keypad
          _buildKeypad(),
        ],
      ),
    );
  }

  Widget _buildKeypad() {
    return Column(
      children: [
        _buildRow(['1', '2', '3']),
        const SizedBox(height: 20),
        _buildRow(['4', '5', '6']),
        const SizedBox(height: 20),
        _buildRow(['7', '8', '9']),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildKeypadButton('*', () {}),
            const SizedBox(width: 40),
            _buildKeypadButton('0', () => _onDigitPress('0')),
            const SizedBox(width: 40),
            _buildKeypadButton('#', _onDelete, icon: Icons.backspace_outlined),
          ],
        ),
      ],
    );
  }

  Widget _buildRow(List<String> digits) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: digits.map((digit) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _buildKeypadButton(digit, () => _onDigitPress(digit)),
        );
      }).toList(),
    );
  }

  Widget _buildKeypadButton(
    String label,
    VoidCallback onTap, {
    IconData? icon,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(40),
      child: Container(
        width: 80,
        height: 80,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.textSecondary.withValues(alpha: 0.3),
          ),
        ),
        child: icon != null
            ? Icon(icon, size: 28, color: AppColors.text)
            : Text(
                label,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.text,
                ),
              ),
      ),
    );
  }
}
