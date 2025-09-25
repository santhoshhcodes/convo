import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:iconsax/iconsax.dart';
import 'Controller/homeController.dart';
import 'Editprofile.dart';
import 'group.dart';
import 'message.dart';
import 'setting.dart';
import 'provider/themeProvider.dart';

class ChatHomePage extends StatefulWidget {
  const ChatHomePage({super.key});

  @override
  State<ChatHomePage> createState() => _ChatHomePageState();
}

class _ChatHomePageState extends State<ChatHomePage> {
  final ChatController controller = Get.put(ChatController());
  late String userId;
  final TextEditingController _searchController = TextEditingController();

  final userimg = [
    {"img": "assets/fy.png"},
  ];

  @override
  void initState() {
    super.initState();
    userId = controller.currentUserId.value;
    _searchController.addListener(() {
      controller.updateSearchQuery(_searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showProfile(BuildContext context, String img, String name) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          content: Stack(
            children: [
              Image(image: AssetImage(img), fit: BoxFit.fill),
              Positioned(
                top: 0.1,
                right: 0.1,
                child: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(CupertinoIcons.xmark),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _refreshData() async {
    await controller.fetchData();
  }

  void _navigateToChat(dynamic friend) {
    final meId = controller.currentUserId.value;
    final from = friend['from'];
    final to = friend['to'];

    String chatPartnerUsername = from['_id'] == meId ? to['username'] : from['username'];
    String chatPartnerId = from['_id'] == meId ? to['_id'] : from['_id'];

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MessagePage(
          username: friend['from']?['username'] ?? 'Unknown',
          receivername: chatPartnerUsername,
          receiverId: chatPartnerId,
        ),
      ),
    );
  }

  Future<bool> _showDeleteConfirmation(BuildContext context, String username) async {
    return await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Remove Friend?"),
        content: Text("Are you sure you want to remove $username from your friends?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text("Remove", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    ) ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF136a8a), Color(0xFF267871)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: const Text("Convo", style: TextStyle(color: Colors.white)),
        actions: [
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, child) {
              bool isDark = themeProvider.isDarkMode;
              return PopupMenuButton<int>(
                color: isDark ? Colors.grey[900] : Colors.white,
                icon: const Icon(Icons.menu_outlined),
                onSelected: (value) {
                  if (value == 1) {
                    Navigator.push(context, MaterialPageRoute(builder: (builder) => EditProfile()));
                  } else if (value == 2) {
                    Navigator.push(context, MaterialPageRoute(builder: (builder) => Setting()));
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 1,
                    child: Row(
                      children: [
                        Icon(Icons.person_add, size: 18, color: isDark ? Colors.white : Colors.black),
                        SizedBox(width: 8),
                        Text("Profile"),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 2,
                    child: Row(
                      children: [
                        Icon(Iconsax.settings, size: 18, color: isDark ? Colors.white : Colors.black),
                        SizedBox(width: 8),
                        Text("Settings"),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body: Obx(() {
        final tab = controller.selectedTab.value;
        final show = controller.showSearch.value;
        final friends = controller.filteredFriends;
        final groups = controller.filteredGroups;
        final requests = controller.requests;
        final isLoading = controller.isLoading.value;

        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark ? [Colors.black, Colors.black87] : [Colors.white, Colors.white],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                // Header with tabs and search
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF136a8a), Color(0xFF267871)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(30),
                      bottomRight: Radius.circular(30),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton(
                        onPressed: () => controller.changeTab(0),
                        child: Text(
                          "Inbox",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: tab == 0 ? Colors.yellow : (isDark ? Colors.black : Colors.white),
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => controller.changeTab(1),
                        child: Text(
                          "Group",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: tab == 1 ? Colors.yellow : (isDark ? Colors.black : Colors.white),
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => controller.changeTab(2),
                        child: Text(
                          "Request",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: tab == 2 ? Colors.yellow : (isDark ? Colors.black : Colors.white),
                          ),
                        ),
                      ),
                      if (tab == 0 || tab == 1)
                        show
                            ? IconButton(
                          onPressed: controller.toggleSearch,
                          icon: Icon(Icons.search, color: isDark ? Colors.black : Colors.white),
                        )
                            : Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: isDark ? Colors.white.withOpacity(0.1) : Colors.white,
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: TextFormField(
                              controller: _searchController,
                              style: TextStyle(
                                color: isDark ? Colors.white : Colors.black,
                              ),
                              decoration: InputDecoration(
                                prefixIcon: Icon(
                                  Iconsax.search_favorite,
                                  color: isDark ? Colors.white : Colors.grey,
                                ),
                                suffixIcon: IconButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    controller.clearSearch();
                                  },
                                  icon: Icon(Iconsax.close_circle, size: 18),
                                ),
                                hintText: tab == 0 ? "Search friends..." : "Search groups...",
                                hintStyle: TextStyle(
                                  color: isDark ? Colors.white70 : Colors.grey,
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(vertical: 15),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                // Main content
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _refreshData,
                    child: Builder(
                      builder: (context) {
                        // Show loading indicator for all tabs when loading
                        if (isLoading &&
                            ((tab == 0 && friends.isEmpty) ||
                                (tab == 1 && groups.isEmpty) ||
                                (tab == 2 && requests.isEmpty))) {
                          return const Center(child: CircularProgressIndicator());
                        }

                        if (tab == 0) {
                          // Inbox Tab
                          if (friends.isEmpty) {
                            return SingleChildScrollView(
                              physics: AlwaysScrollableScrollPhysics(),
                              child: SizedBox(
                                height: MediaQuery.of(context).size.height * 0.7,
                                child: Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.group_outlined,
                                        size: 80,
                                        color: Colors.grey,
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        controller.searchQuery.isNotEmpty ? "No friends found" : "No Friends Yet",
                                        style: TextStyle(
                                          fontSize: 20,
                                          color: isDark ? Colors.white70 : Colors.black54,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        controller.searchQuery.isNotEmpty
                                            ? "Try a different search term"
                                            : "Search and add new friends!",
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: isDark ? Colors.white54 : Colors.black38,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          } else {
                            return ListView.builder(
                              physics: AlwaysScrollableScrollPhysics(),
                              itemCount: friends.length,
                              itemBuilder: (context, index) {
                                final friend = friends[index];
                                String username = friend['from']?['username'] ?? 'Unknown';

                                return Dismissible(
                                  key: Key(friend['_id'] ?? index.toString()),
                                  background: Container(
                                    color: Colors.red,
                                    alignment: Alignment.centerLeft,
                                    padding: EdgeInsets.only(left: 20),
                                    child: Icon(Icons.delete, color: Colors.white),
                                  ),
                                  secondaryBackground: Container(
                                    color: Colors.blue,
                                    alignment: Alignment.centerRight,
                                    padding: EdgeInsets.only(right: 20),
                                    child: Icon(Icons.message, color: Colors.white),
                                  ),
                                  confirmDismiss: (direction) async {
                                    if (direction == DismissDirection.endToStart) {
                                      _navigateToChat(friend);
                                      return false;
                                    } else {
                                      return await _showDeleteConfirmation(context, username);
                                    }
                                  },
                                  onDismissed: (direction) {
                                    if (direction == DismissDirection.startToEnd) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text("$username removed")),
                                      );
                                    }
                                  },
                                  child: ListTile(
                                    leading: GestureDetector(
                                      onTap: () => _showProfile(
                                        context,
                                        userimg[index % userimg.length]["img"]!,
                                        username,
                                      ),
                                      child: CircleAvatar(
                                        radius: 25,
                                        backgroundImage: AssetImage("assets/fy.png"),
                                      ),
                                    ),
                                    title: Text(
                                      username,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: isDark ? Colors.white : Colors.black,
                                      ),
                                    ),
                                    subtitle: Text(
                                      "Hey there! I'm using ChatApp",
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: isDark ? Colors.white70 : Colors.black54,
                                      ),
                                    ),
                                    trailing: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          "10:45 AM",
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: isDark ? Colors.white70 : Colors.black45,
                                          ),
                                        ),
                                        Container(
                                          padding: EdgeInsets.all(6),
                                          decoration: BoxDecoration(
                                            color: Colors.green,
                                            shape: BoxShape.circle,
                                          ),
                                          child: Text(
                                            "2",
                                            style: TextStyle(fontSize: 12, color: Colors.white),
                                          ),
                                        ),
                                      ],
                                    ),
                                    onTap: () => _navigateToChat(friend),
                                  ),
                                );
                              },
                            );
                          }
                        } else if (tab == 1) {
                          // Group Tab
                          if (groups.isEmpty) {
                            return SingleChildScrollView(
                              physics: AlwaysScrollableScrollPhysics(),
                              child: SizedBox(
                                height: MediaQuery.of(context).size.height * 0.7,
                                child: Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.group_add_outlined,
                                        size: 80,
                                        color: Colors.grey,
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        controller.searchQuery.isNotEmpty ? "No groups found" : "No Groups Yet",
                                        style: TextStyle(
                                          fontSize: 20,
                                          color: isDark ? Colors.white70 : Colors.black54,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        controller.searchQuery.isNotEmpty
                                            ? "Try a different search term"
                                            : "Create a group to get started!",
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: isDark ? Colors.white54 : Colors.black38,
                                        ),
                                      ),
                                      if (!controller.searchQuery.isNotEmpty) ...[
                                        const SizedBox(height: 20),
                                        ElevatedButton(
                                          onPressed: () => Navigator.push(
                                            context,
                                            MaterialPageRoute(builder: (builder) => Group()),
                                          ),
                                          child: Text("Create Group"),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            );
                          } else {
                            return ListView.builder(
                              physics: AlwaysScrollableScrollPhysics(),
                              itemCount: groups.length,
                              itemBuilder: (context, index) {
                                final group = groups[index];
                                return ListTile(
                                  leading: CircleAvatar(
                                    radius: 25,
                                    backgroundColor: Colors.blue,
                                    child: Icon(Icons.group, color: Colors.white),
                                  ),
                                  title: Text(
                                    group['name'] ?? 'Unknown Group',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: isDark ? Colors.white : Colors.black,
                                    ),
                                  ),
                                  subtitle: Text(
                                    "${group['members']?.length ?? 0} members",
                                    style: TextStyle(
                                      color: isDark ? Colors.white70 : Colors.black54,
                                    ),
                                  ),
                                  trailing: Icon(Icons.arrow_forward_ios, size: 16),
                                  onTap: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text("Opening ${group['name']}")),
                                    );
                                  },
                                );
                              },
                            );
                          }
                        } else {
                          // Requests Tab
                          if (requests.isEmpty) {
                            return SingleChildScrollView(
                              physics: AlwaysScrollableScrollPhysics(),
                              child: SizedBox(
                                height: MediaQuery.of(context).size.height * 0.7,
                                child: Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.group_add_outlined, size: 80, color: Colors.grey),
                                      const SizedBox(height: 10),
                                      Text(
                                        "No Request Yet",
                                        style: TextStyle(
                                          fontSize: 20,
                                          color: isDark ? Colors.white70 : Colors.black54,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          } else {
                            return ListView.builder(
                              physics: AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.all(16),
                              itemCount: requests.length,
                              itemBuilder: (context, index) {
                                final req = requests[index];
                                return Card(
                                  elevation: 3,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  margin: const EdgeInsets.symmetric(vertical: 8),
                                  child: ListTile(
                                    leading: CircleAvatar(
                                      radius: 25,
                                      backgroundImage: AssetImage(req["image"] ?? "assets/fy.png"),
                                    ),
                                    title: Text(
                                      req["from"]["username"] ?? "",
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: isDark ? Colors.white : Colors.black87,
                                      ),
                                    ),
                                    subtitle: const Text("wants to connect with you", style: TextStyle(fontSize: 13)),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        TextButton(
                                          style: TextButton.styleFrom(
                                            backgroundColor: Colors.green.shade300,
                                            foregroundColor: Colors.white,
                                            padding: EdgeInsets.all(6),
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                                          ),
                                          onPressed: () async {
                                            await controller.patchRequest(req['_id'], 'accepted');
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(content: Text("Accepted ${req['from']['username']}")),
                                            );
                                          },
                                          child: Text("Accept"),
                                        ),
                                        SizedBox(width: 8),
                                        TextButton(
                                          style: TextButton.styleFrom(
                                            backgroundColor: Colors.red.shade300,
                                            foregroundColor: Colors.white,
                                            padding: EdgeInsets.all(6),
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                                          ),
                                          onPressed: () async {
                                            await controller.patchRequest(req['_id'], 'rejected');
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(content: Text("Rejected ${req['from']['username']}")),
                                            );
                                          },
                                          child: Text("Reject"),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            );
                          }
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
      floatingActionButton: Obx(
            () => Visibility(
          visible: controller.selectedTab.value == 1,
          child: FloatingActionButton(
            backgroundColor: Colors.teal,
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (builder) => Group())),
            child: Icon(Icons.group_add, color: Colors.white),
          ),
        ),
      ),
    );
  }
}