import 'dart:convert';
import 'package:chatapp/friends.dart';
import 'package:chatapp/provider/themeProvider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:iconsax/iconsax.dart';

import 'Controller/searchController.dart';

class SearchUser extends StatefulWidget {
  const SearchUser({super.key});

  @override
  State<SearchUser> createState() => _SearchUserState();
}

class _SearchUserState extends State<SearchUser> {
  final SearchUserController controller = Get.put(SearchUserController());

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context);
    bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.grey[50],
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text("Searching users...", style: TextStyle(fontSize: 16)),
              ],
            ),
          );
        } else if (controller.isError.value) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  "Something went wrong",
                  style: TextStyle(fontSize: 18, color: isDark ? Colors.white70 : Colors.black54),
                ),
                const SizedBox(height: 8),
                Text(
                  "Please check your connection",
                  style: TextStyle(fontSize: 14, color: isDark ? Colors.white54 : Colors.black45),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => controller.searchUser(controller.searchController.text),
                  child: Text("Try Again"),
                ),
              ],
            ),
          );
        } else {
          return SafeArea(
            child: Column(
              children: [
                // Header Section
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF136a8a), Color(0xFF267871)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(30),
                      bottomRight: Radius.circular(30),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Discover People",
                        style: TextStyle(
                          fontSize: 28,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Connect with friends and colleagues",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: controller.searchController,
                          onChanged: controller.searchUser,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            prefixIcon: Icon(Iconsax.search_normal, color: Colors.white.withOpacity(0.7)),
                            suffixIcon: controller.searchController.text.isNotEmpty
                                ? IconButton(
                              onPressed: () {
                                controller.searchController.clear();
                                controller.searchUser('');
                              },
                              icon: Icon(Iconsax.close_circle, color: Colors.white.withOpacity(0.7)),
                            )
                                : null,
                            hintText: "Search by username...",
                            hintStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Content Section
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Section Title
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
                          child: Row(
                            children: [
                              Icon(Iconsax.people, size: 20, color: isDark ? Colors.white70 : Colors.grey[700]),
                              const SizedBox(width: 8),
                              Text(
                                controller.searchController.text.isEmpty
                                    ? "Suggested Users"
                                    : "Search Results",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                "${controller.filteredProfile.length} users",
                                style: TextStyle(
                                  fontSize: 14,
                                  color: isDark ? Colors.white54 : Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Users Grid
                        Expanded(
                          child: controller.filteredProfile.isEmpty
                              ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Iconsax.people,
                                  size: 80,
                                  color: isDark ? Colors.white30 : Colors.grey[400],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  controller.searchController.text.isEmpty
                                      ? "No users found"
                                      : "No users match your search",
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: isDark ? Colors.white70 : Colors.black54,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  controller.searchController.text.isEmpty
                                      ? "Try searching for specific users"
                                      : "Try different keywords",
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: isDark ? Colors.white54 : Colors.grey[600],
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          )
                              : GridView.builder(
                            padding: const EdgeInsets.all(8),
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 0.95,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                            ),
                            itemCount: controller.filteredProfile.length,
                            itemBuilder: (BuildContext context, int index) {
                              final user = controller.filteredProfile[index];
                              return GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => Friends(
                                        img: user.img ?? "assets/fy.png",
                                        name: user.username ?? "",
                                        userId: controller.currentUserId,
                                        targetUserId: user.userID ?? "",
                                        status: user.status,
                                      ),
                                    ),
                                  );
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: isDark ? Colors.grey[800] : Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.05),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                    border: Border.all(
                                      color: isDark ? Colors.grey[700]! : Colors.grey[200]!,
                                      width: 1,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      SizedBox(height: 5,),
                                      // Profile Image
                                      Container(
                                        margin: const EdgeInsets.all(12),
                                        width: 90,
                                        height: 90,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: const Color(0xFF267871),
                                            width: 2,
                                          ),
                                        ),
                                        child: ClipOval(
                                          child: user.img != null && user.img!.isNotEmpty
                                              ? Image.network(
                                            user.img!,
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, error, stackTrace) {
                                              return Image.asset("assets/fy.png", fit: BoxFit.cover);
                                            },
                                          )
                                              : Image.asset("assets/fy.png", fit: BoxFit.cover),
                                        ),
                                      ),

                                      // User Info
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 12),
                                        child: Column(
                                          children: [
                                            Text(
                                              user.username ?? "Unknown",
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                                color: isDark ? Colors.white : Colors.black87,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              textAlign: TextAlign.center,
                                            ),
                                            const SizedBox(height: 5),
                                            // Removed bio field since it's causing the error
                                            // You can add it back when your user model has bio property
                                          ],
                                        ),
                                      ),

                                      const Spacer(),

                                      // Status Badge
                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.symmetric(vertical: 8),
                                        decoration: BoxDecoration(
                                          color: _getStatusColor(user.status, isDark),
                                          borderRadius: const BorderRadius.only(
                                            bottomLeft: Radius.circular(16),
                                            bottomRight: Radius.circular(16),
                                          ),
                                        ),
                                        child: Text(
                                          _getStatusText(user.status),
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Colors.white,
                                            fontWeight: FontWeight.w500,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }
      }),
    );
  }

  Color _getStatusColor(String? status, bool isDark) {
    switch (status) {
      case 'accepted':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      default:
        return isDark ? const Color(0xFF267871) : const Color(0xFF136a8a);
    }
  }

  String _getStatusText(String? status) {
    switch (status) {
      case 'accepted':
        return 'Friends';
      case 'pending':
        return 'Request Sent';
      default:
        return 'Add Friend';
    }
  }
}