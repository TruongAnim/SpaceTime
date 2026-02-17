import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../../../core/values/app_colors.dart';

class LoginView extends GetView<AuthController> {
  const LoginView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.mark_chat_unread_rounded, // Messenger-like icon
                size: 80,
                color: AppColors.primary,
              ),
              const SizedBox(height: 30),
              Obx(
                () => Text(
                  controller.isLogin.value ? 'Login' : 'Sign Up',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              const SizedBox(height: 30),
              Obx(
                () => !controller.isLogin.value
                    ? TextField(
                        controller: controller.nameController,
                        decoration: const InputDecoration(
                          labelText: 'Name',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.person),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              Obx(
                () => !controller.isLogin.value
                    ? const SizedBox(height: 20)
                    : const SizedBox.shrink(),
              ),
              TextField(
                controller: controller.emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 20),
              TextField(
                controller: controller.passwordController,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock),
                ),
                obscureText: true,
              ),
              const SizedBox(height: 30),
              Obx(
                () => controller.isLoading.value
                    ? const CircularProgressIndicator()
                    : ElevatedButton(
                        onPressed: controller.submit,
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                        ),
                        child: Text(
                          controller.isLogin.value ? 'LOGIN' : 'SIGN UP',
                        ),
                      ),
              ),
              const SizedBox(height: 20),
              TextButton(
                onPressed: controller.toggleView,
                child: Obx(
                  () => Text(
                    controller.isLogin.value
                        ? 'Create an account'
                        : 'Already have an account? Login',
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: controller.googleSignIn,
                icon: const Icon(Icons.g_mobiledata, size: 30),
                label: const Text('Sign in with Google'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
