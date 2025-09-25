import 'dart:convert';

import 'package:chatapp/provider/themeProvider.dart';
import 'package:chatapp/setting.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'Editprofile.dart';
import 'group.dart';
import 'message.dart';

class ChatHomePage extends StatefulWidget {
  const ChatHomePage({super.key});

  @override
  State<ChatHomePage> createState() => _ChatHomePageState();
}

class _ChatHomePageState extends State<ChatHomePage> {
  bool show = true;
  int selectedTab = 0;

  String currentUserId = "";

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
  }

  Future<void> _loadCurrentUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? id = prefs.getString("_id");
    if (id != null && id.isNotEmpty) {
      setState(() {
        currentUserId = id;
      });
      await loadRequests(); // Fetch requests after getting userId
    }
  }


  Future<List<dynamic>> getRequests(String userId) async {
    final url = 'http://localhost:3000/convo/getRequests?userId=$userId';
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load requests');
    }
  }

  List<dynamic> friends = [];

  Future<void> loadFriends() async {
    if (currentUserId.isEmpty) return;
    try {
      final fetchedFriends = await getRequests(currentUserId);
      setState(() {
        friends = fetchedFriends;
      });
    } catch (e) {
      print('Error loading friends: $e');
    }
  }


  Future<http.Response> patchRequest(String requestId, String status) async {
    const url = 'http://localhost:3000/convo/patchRequest';
    final response = await http.patch(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'requestId': requestId,
        'status': status,
      }),
    );
    return response;
  }

  List<dynamic> requests = [];

  Future<void> loadRequests() async {
    if (currentUserId.isEmpty) return; // Wait until user ID is loaded
    try {
      final fetchedRequests = await getRequests(currentUserId);
      setState(() {
        requests = fetchedRequests;
      });
    } catch (e) {
      print("Failed to load requests: $e");
    }
  }

  var userimg = [
    {"img": "assets/fy.png"},
    {"img": "assets/fy.png"},
    {"img": "assets/fy.png"},
    {"img": "assets/fy.png"},
    {"img": "assets/fy.png"},
    {"img": "assets/fy.png"},
    {"img": "assets/fy.png"},
    {"img": "assets/fy.png"},
    {"img": "assets/fy.png"},
  ];

  // final List<Map<String, String>> friends = [];
  List user = [
    "santhosh",
    "Nikhil",
    "Kannan",
    "Muthu",
    "vini",
    "Laksh",
    "pradeep",
    "nandu",
    "vicky",
  ];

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
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: Icon(CupertinoIcons.xmark),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context);

    bool isDark = Theme
        .of(context)
        .brightness == Brightness.dark;
    final size = MediaQuery
        .of(context)
        .size;
    final height = size.height;
    final width = size.width;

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
        title: Text("Convo", style: TextStyle(color: Colors.white)),
        actions: [
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, child) {
              bool isDark = themeProvider.isDarkMode;
              return PopupMenuButton<int>(
                color: isDark ? Colors.grey[900] : Colors.white,
                icon: Icon(Icons.menu_outlined),
                onSelected: (value) {
                  if (value == 1) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (builder) => EditProfile()),
                    );
                  } else if (value == 2) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (builder) => Setting()),
                    );
                  }
                },
                itemBuilder: (context) =>
                [
                  PopupMenuItem(
                    value: 1,
                    child: Row(
                      children: [
                        Icon(
                          Icons.person_add,
                          size: 18,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                        SizedBox(width: 8),
                        Text("Profile"),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 2,
                    child: Row(
                      children: [
                        Icon(
                          Icons.settings,
                          size: 18,
                          color: isDark ? Colors.white : Colors.black,
                        ),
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
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [Colors.black, Colors.black87]
                : [Colors.white, Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF136a8a), Color(0xFF267871)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                ),
                child:
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (show) ...[
                      TextButton(
                        onPressed: () {
                          setState(() {
                            selectedTab = 0;
                          });
                        },
                        child: Text(
                          "Inbox",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: selectedTab == 0
                                ? Colors.yellow
                                : isDark
                                ? Colors.black
                                : Colors.white,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            selectedTab = 1;
                          });
                        },
                        child: Text(
                          "Group",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: selectedTab == 1
                                ? Colors.yellow
                                : isDark
                                ? Colors.black
                                : Colors.white,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            selectedTab = 2;
                          });
                        },
                        child: Text(
                          "Request",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: selectedTab == 2
                                ? Colors.yellow
                                : isDark
                                ? Colors.black
                                : Colors.white,
                          ),
                        ),
                      ),
                    ],
                    if (selectedTab == 0 || selectedTab == 1)
                      show ? IconButton(
                        onPressed: () {
                          setState(() {
                            show = !show;
                          });
                        },
                        icon: Icon(
                          Icons.search,
                          color: isDark ? Colors.black : Colors.white,
                        ),) : Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: isDark
                                ? Colors.white.withOpacity(0.1)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: TextFormField(
                            style: TextStyle(
                              color: isDark ? Colors.white : Colors.black,
                            ),
                            decoration: InputDecoration(
                              prefixIcon: Icon(
                                Icons.search,
                                color: isDark ? Colors.white : Colors.grey,
                              ),
                              suffixIcon: IconButton(
                                onPressed: () {
                                  setState(() {
                                    show = !show;
                                  });
                                },
                                icon: Icon(CupertinoIcons.xmark),
                              ),
                              hintText: "Search",
                              hintStyle: TextStyle(
                                color: isDark ? Colors.white70 : Colors.grey,
                              ),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(
                                vertical: 15,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: Builder(
                  builder: (context) {
                    if (selectedTab == 0) {
                      return user.isEmpty
                          ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.group_outlined,
                              size: 80,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 10),
                            Text(
                              "No Friends Yet",
                              style: TextStyle(
                                fontSize: 20,
                                color: isDark ? Colors.white70 : Colors.black54,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              "Search and add new friends!",
                              style: TextStyle(
                                fontSize: 14,
                                color: isDark ? Colors.white54 : Colors.black38,
                              ),
                            ),
                          ],
                        ),
                      )
                          : ListView.builder(
                        itemCount: user.length,
                        itemBuilder: (context, index) {
                          return ListTile(
                            leading: GestureDetector(
                              onTap: () {
                                _showProfile(
                                  context,
                                  userimg[index]["img"]!,
                                  user[index],
                                );
                              },
                              child: CircleAvatar(
                                radius: 25,
                                backgroundImage: AssetImage(
                                  "assets/fy.png",
                                ),
                              ),
                            ),
                            title: Text(
                              user[index] ?? "",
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
                                    color: isDark ? Colors.white70 : Colors
                                        .black45,
                                  ),
                                ),
                                Container(
                                  padding: EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: Colors.green,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    "2", // unread count
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (builder) =>
                                      Message(username: user[index]),
                                ),
                              );
                            },
                          );
                        },
                      );
                    } else if (selectedTab == 1) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.group_add_outlined,
                              size: 80,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 10),
                            Text(
                              "Create Group ",
                              style: TextStyle(
                                fontSize: 20,
                                color: isDark ? Colors.white70 : Colors.black54,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              "Create a Group is Make Connection!",
                              style: TextStyle(
                                fontSize: 14,
                                color: isDark ? Colors.white54 : Colors.black38,
                              ),
                            ),
                          ],
                        ),
                      );
                    } else {
                      // Wrap requests tab with RefreshIndicator for pull-to-refresh
                      return RefreshIndicator(
                        onRefresh: loadRequests,
                        child: requests.isEmpty
                            ? ListView(
                          // Use ListView for RefreshIndicator compatibility when list is empty
                          children: [
                            SizedBox(
                              height: MediaQuery
                                  .of(context)
                                  .size
                                  .height * 0.3,
                            ),
                            Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.group_add_outlined,
                                    size: 80,
                                    color: Colors.grey,
                                  ),
                                  SizedBox(height: 10),
                                  Text(
                                    "No Request Yet",
                                    style: TextStyle(
                                      fontSize: 20,
                                      color: isDark ? Colors.white70 : Colors
                                          .black54,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        )
                            : ListView.builder(
                          physics: AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsets.all(16),
                          itemCount: requests.length,
                          itemBuilder: (context, index) {
                            final req = requests[index];
                            return Card(
                              elevation: 3,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              margin: EdgeInsets.symmetric(vertical: 8),
                              child: ListTile(
                                leading: CircleAvatar(
                                  radius: 25,
                                  backgroundImage: AssetImage(
                                      req["image"] ?? "assets/fy.png"),
                                ),
                                title: Text(
                                  req["from"]["username"] ?? "",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: isDark ? Colors.white : Colors
                                        .black87,
                                  ),
                                ),
                                subtitle: Text(
                                  "wants to connect with you",
                                  style: TextStyle(
                                    color: isDark ? Colors.white70 : Colors
                                        .black54,
                                    fontSize: 13,
                                  ),
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      tooltip: "Accept",
                                      iconSize: 20,
                                      padding: const EdgeInsets.all(6),
                                      style: IconButton.styleFrom(
                                        minimumSize: const Size(32, 32),
                                        backgroundColor: Colors.green,
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                              6),
                                        ),
                                      ),
                                      icon: Icon(Icons.check),
                                      onPressed: () async {
                                        final response = await patchRequest(
                                            req['_id'], 'accepted');
                                        if (response.statusCode == 200) {
                                          await loadRequests();
                                          await loadFriends();
                                          ScaffoldMessenger
                                              .of(context)
                                              .showSnackBar(
                                            SnackBar(content: Text(
                                                "Accepted ${req['from']['username']}")),
                                          );
                                        }
                                      },
                                    ),

                                    SizedBox(width: 6),
                                    IconButton(
                                      tooltip: "Decline",
                                      iconSize: 20,
                                      padding: EdgeInsets.all(6),
                                      style: IconButton.styleFrom(
                                        minimumSize: Size(32, 32),
                                        backgroundColor: Colors.red,
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                              6),
                                        ),
                                      ),
                                      icon: Icon(Icons.close),
                                      onPressed: () async {
                                        final response = await patchRequest(
                                            req['_id'], 'rejected');
                                        if (response.statusCode == 200) {
                                          await loadRequests();
                                          ScaffoldMessenger
                                              .of(context)
                                              .showSnackBar(
                                            SnackBar(content: Text(
                                                "Declined ${req['from']['username']}")),
                                          );
                                        }
                                      },
                                    ),

                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    }
                  },
                ),
              )

            ],
          ),
        ),
      ),
      floatingActionButton: selectedTab == 1
          ? FloatingActionButton(
        backgroundColor: Colors.teal,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (builder) => Group()),
          );
        },
        child: Icon(
          Icons.group_add,
          color: isDark ? Colors.white : Colors.black,
        ),
      )
          : null,
    );
  }
}

