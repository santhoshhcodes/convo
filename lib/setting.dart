import 'package:chatapp/bottom.dart';
import 'package:chatapp/login%20screen/login.dart';
import 'package:chatapp/Editprofile.dart';
import 'package:chatapp/provider/themeProvider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:provider/provider.dart';

import 'home.dart';

class Setting extends StatelessWidget {
  const Setting({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    bool isDark = themeProvider.isDarkMode;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(55),
        child: ClipRRect(
          // borderRadius:  BorderRadius.vertical(
          //   bottom: Radius.circular(30),
          // ),
          child: AppBar(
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
            leading:  IconButton(onPressed: (){
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) => bottomNav(), // Pass integer instead of [0]
                ),(route) => false
              );

            }, icon: Icon(Icons.arrow_back_ios_new)),
            title:  Text("Settings", style: TextStyle(color: Colors.white)),
          ),
        ),
      ),
        body: ListView(
          children: [
            // Profile Section
            ListTile(
              leading: CircleAvatar(backgroundImage: AssetImage("assets/user.png")),
              title: Text("My Profile", style: TextStyle(color: isDark ? Colors.white : Colors.black)),
              subtitle: Text("Tap to edit", style: TextStyle(color: isDark ? Colors.white54 : Colors.black54)),
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (builder)=> EditProfile()));
              },
            ),
            Divider(),

            // Account Settings
            ListTile(
              leading: Icon(Icons.lock, color: isDark ? Colors.white : Colors.black),
              title: Text("Privacy", style: TextStyle(color: isDark ? Colors.white : Colors.black)),
              onTap: () {},
            ),
            ListTile(
              leading: Icon(Icons.notifications, color: isDark ? Colors.white : Colors.black),
              title: Text("Notifications", style: TextStyle(color: isDark ? Colors.white : Colors.black)),
              onTap: () {},
            ),
            ListTile(
              leading: Icon(Icons.people_alt, color: isDark ? Colors.white : Colors.black),
              title: Text("Friends", style: TextStyle(color: isDark ? Colors.white : Colors.black)),
              onTap: () {},
            ),

            // Theme Toggle
            SwitchListTile(
              title: Text("Dark Mode", style: TextStyle(color: isDark ? Colors.white : Colors.black)),
              value: isDark,
              onChanged: (value) {
                themeProvider.toggleTheme();
              },
            ),

            // Logout
            ListTile(
              leading: Icon(Icons.exit_to_app, color: Colors.red),
              title: Text("Logout", style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (builder)=>Login()), (Route)=> false);
              },
            ),
          ],
        )

    );
  }
}
