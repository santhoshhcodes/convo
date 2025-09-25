import 'dart:ui';
import 'package:chatapp/post.dart';
import 'package:chatapp/Editprofile.dart';
import 'package:chatapp/post/postScreen.dart';
import 'package:chatapp/post/postfeed.dart' hide PostScreen;
import 'package:chatapp/profile.dart';
import 'package:chatapp/seachuser.dart';
import 'package:chatapp/setting.dart';
import 'package:chatapp/provider/themeProvider.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'home.dart';

class bottomNav extends StatefulWidget {
  const bottomNav({super.key});

  @override
  State<bottomNav> createState() => _bottomNavState();
}

class _bottomNavState extends State<bottomNav> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context);
    bool isDark = Theme.of(context).brightness == Brightness.dark;

    final screens = [
      ChatHomePage(),
      SearchUser(),
      PostFeedScreen(),
      Profile(),
    ];

    void tap(index) {
      setState(() {
        _index = index;
      });
    }

    return Scaffold(
      body: screens[_index],

      bottomNavigationBar: ClipRRect(

        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: BottomNavigationBar(
            backgroundColor: (isDark ? Colors.black54 : Colors.white.withOpacity(0.6)),
            elevation: 0,
            selectedItemColor: Color(0xFF267871),
            unselectedItemColor: isDark ? Colors.white70 : Colors.black87,
            type: BottomNavigationBarType.fixed,
            items: [
              BottomNavigationBarItem(
                icon: Icon(Icons.chat),
                label: "Chat",
              ),
              BottomNavigationBarItem(
                icon: Icon(CupertinoIcons.search),
                label: "Search",
              ),
              BottomNavigationBarItem(
                icon: Icon(CupertinoIcons.plus_app),
                label: "post",
              ),
              BottomNavigationBarItem(
                icon: Icon(CupertinoIcons.profile_circled),
                label: "Profile",
              ),
            ],
            currentIndex: _index,
            onTap: tap,
          ),
        ),
      ),
    );
  }
}
