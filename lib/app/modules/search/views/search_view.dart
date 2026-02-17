import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/search_app_controller.dart';
import '../../common/widgets/custom_network_image.dart';
import '../../../core/values/app_colors.dart';

class SearchView extends GetView<SearchAppController> {
  const SearchView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        iconTheme: const IconThemeData(color: AppColors.text),
        title: TextField(
          controller: controller.searchController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Search users...',
            border: InputBorder.none,
            hintStyle: TextStyle(color: AppColors.textSecondary),
          ),
          style: const TextStyle(color: AppColors.text, fontSize: 18),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.allUsers.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.filteredUsers.isEmpty) {
          return const Center(child: Text('No users found'));
        }

        return ListView.builder(
          itemCount: controller.filteredUsers.length,
          itemBuilder: (context, index) {
            final user = controller.filteredUsers[index];
            final userName = user.name ?? 'Unknown User';
            final userEmail = user.email ?? 'No Email';
            final userPhoto = user.photoUrl;

            return ListTile(
              leading: CustomNetworkImage(
                imageUrl: userPhoto,
                width: 40,
                height: 40,
                shape: BoxShape.circle,
                backgroundColor: AppColors.primary.withValues(alpha: 0.2),
                errorWidget: Center(
                  child: Text(
                    userName.isNotEmpty ? userName[0].toUpperCase() : '?',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
              title: Text(userName),
              subtitle: Text(userEmail),
              onTap: () => controller.onUserTap(user),
            );
          },
        );
      }),
    );
  }
}
