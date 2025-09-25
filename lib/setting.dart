import 'package:chatapp/bottom.dart';
import 'package:chatapp/login%20screen/login.dart';
import 'package:chatapp/Editprofile.dart';
import 'package:chatapp/provider/themeProvider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:provider/provider.dart';
import 'package:iconsax/iconsax.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'home.dart';

class Setting extends StatefulWidget {
  const Setting({super.key});

  @override
  State<Setting> createState() => _SettingState();
}

class _SettingState extends State<Setting> {
  String? currentUsername;
  String? currentEmail;
  bool _isNotificationsExpanded = false; // Track notifications expansion state

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      currentUsername = prefs.getString("username");
      currentEmail = prefs.getString("email");
    });
  }

  void showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Iconsax.logout,
                  size: 64,
                  color: Colors.red,
                ),
                const SizedBox(height: 16),
                Text(
                  "Logout?",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  "Are you sure you want to logout?",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.of(ctx).pop();
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          "Cancel",
                          style: TextStyle(
                            color: Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(builder: (builder) => Login()),
                                (Route) => false,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text("Logout"),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    bool isDark = themeProvider.isDarkMode;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF136a8a), Color(0xFF267871)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        leading: IconButton(
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => bottomNav()),
                  (route) => false,
            );
          },
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
        ),
        title: const Text("Settings", style: TextStyle(color: Colors.white)),
      ),
      body: Container(
        color: isDark ? Colors.grey[900] : Colors.grey[50],
        child: Column(
          children: [
            // Header Card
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
              ),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 40,
                    backgroundImage: AssetImage("assets/user.png"),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    currentUsername ?? "User",
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    currentEmail ?? "user@example.com",
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: ListView(
                  children: [
                    // Account Section
                    _buildSectionHeader("ACCOUNT"),
                    _buildSettingItem(
                      icon: Iconsax.profile_circle,
                      title: "Edit Profile",
                      subtitle: "Update your personal information",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (builder) => EditProfile()),
                        );
                      },
                      isDark: isDark,
                    ),
                    _buildSettingItem(
                      icon: Iconsax.security_safe,
                      title: "Privacy & Security",
                      subtitle: "Manage your privacy settings",
                      onTap: () {},
                      isDark: isDark,
                    ),
                    _buildSettingItem(
                      icon: Iconsax.people,
                      title: "Friends & Connections",
                      subtitle: "Manage your friend list",
                      onTap: () {},
                      isDark: isDark,
                    ),

                    const SizedBox(height: 8),

                    // Preferences Section
                    _buildSectionHeader("PREFERENCES"),

                    // Expandable Notifications Item
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.grey[800] : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          ListTile(
                            leading: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: const Color(0xFF267871).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Iconsax.notification,
                                color: const Color(0xFF267871),
                                size: 20,
                              ),
                            ),
                            title: Text(
                              "Notifications",
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                            subtitle: Text(
                              "Customize your notifications",
                              style: TextStyle(
                                color: isDark ? Colors.white60 : Colors.grey[600],
                                fontSize: 12,
                              ),
                            ),
                            trailing: Icon(
                              _isNotificationsExpanded
                                  ? Iconsax.arrow_up_2
                                  : Iconsax.arrow_down_1,
                              color: isDark ? Colors.white60 : Colors.grey[400],
                              size: 18,
                            ),
                            onTap: () {
                              setState(() {
                                _isNotificationsExpanded = !_isNotificationsExpanded;
                              });
                            },
                          ),
                          if (_isNotificationsExpanded)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Divider(
                                    color: isDark ? Colors.grey[700] : Colors.grey[300],
                                  ),
                                  const SizedBox(height: 12),
                                  _buildNotificationOption(
                                    "Push Notifications",
                                    "Receive push notifications",
                                    true,
                                    isDark,
                                  ),
                                  _buildNotificationOption(
                                    "Email Notifications",
                                    "Receive email updates",
                                    false,
                                    isDark,
                                  ),
                                  _buildNotificationOption(
                                    "Sound",
                                    "Play sound for notifications",
                                    true,
                                    isDark,
                                  ),
                                  _buildNotificationOption(
                                    "Vibration",
                                    "Vibrate for notifications",
                                    true,
                                    isDark,
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),

                    // Dark Mode Toggle
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.grey[800] : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: SwitchListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                        title: Text(
                          isDark ? "Light Mode" : "Dark Mode",
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        subtitle: Text(
                          isDark ? "Switch to light theme" : "Switch to dark theme",
                          style: TextStyle(
                            color: isDark ? Colors.white60 : Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                        secondary: Icon(
                          isDark ? Iconsax.sun_1 : Iconsax.moon,
                          color: isDark ? Colors.orange : Colors.yellow,
                        ),
                        value: isDark,
                        onChanged: (value) {
                          themeProvider.toggleTheme();
                        },
                      ),
                    ),

                    _buildSettingItem(
                      icon: Iconsax.language_circle,
                      title: "Language",
                      subtitle: "App language settings",
                      onTap: () {},
                      isDark: isDark,
                    ),

                    const SizedBox(height: 8),

                    // Support Section
                    _buildSectionHeader("SUPPORT"),
                    _buildSettingItem(
                      icon: Iconsax.info_circle,
                      title: "About App",
                      subtitle: "Version 1.0.0",
                      onTap: () {},
                      isDark: isDark,
                    ),
                    _buildSettingItem(
                      icon: Iconsax.support,
                      title: "Help & Support",
                      subtitle: "Get help and contact support",
                      onTap: () {},
                      isDark: isDark,
                    ),
                    _buildSettingItem(
                      icon: Iconsax.shield_tick,
                      title: "Terms & Privacy",
                      subtitle: "App terms and privacy policy",
                      onTap: () {},
                      isDark: isDark,
                    ),

                    const SizedBox(height: 24),

                    // Logout Button
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      child: ElevatedButton.icon(
                        onPressed: () {
                          showLogoutDialog(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red.withOpacity(0.9),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        icon: const Icon(Iconsax.logout, size: 20),
                        label: const Text(
                          "Logout",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationOption(String title, String subtitle, bool value, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    color: isDark ? Colors.white : Colors.black87,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: isDark ? Colors.white60 : Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: (newValue) {
              // Handle notification toggle
            },
            activeColor: const Color(0xFF267871),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.grey,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSettingItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[800] : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFF267871).withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: const Color(0xFF267871),
            size: 20,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            color: isDark ? Colors.white60 : Colors.grey[600],
            fontSize: 12,
          ),
        ),
        trailing: Icon(
          Iconsax.arrow_right_3,
          color: isDark ? Colors.white60 : Colors.grey[400],
          size: 18,
        ),
        onTap: onTap,
      ),
    );
  }
}