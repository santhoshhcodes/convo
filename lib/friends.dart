import 'dart:convert';
import 'package:chatapp/provider/themeProvider.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Friends extends StatefulWidget {
  final String targetUserId;
  final String img;
  final String name;
  final String userId;
  final String status;

  const Friends({
    super.key,
    required this.img,
    required this.name,
    required this.targetUserId,
    required this.userId,
    required this.status,
  });

  @override
  State<Friends> createState() => _FriendsState();
}

class _FriendsState extends State<Friends> {
  late String status; // Local state for reactive updates
  String currentUserId = "";
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    status = widget.status; // copy initial status
    _loadCurrentUserId();
  }

  Future<void> _loadCurrentUserId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? id = prefs.getString("_id");
    if (id != null && id.isNotEmpty) {
      setState(() {
        currentUserId = id;
      });
    }
  }

  Future<http.Response> sendRequest(String fromUserId, String toUserId) async {
    if (fromUserId.isEmpty || toUserId.isEmpty) {
      throw Exception("Invalid user IDs: from=$fromUserId, to=$toUserId");
    }

    const String url = 'http://localhost:3000/convo/postRequest'; // Update with your backend IP if testing on device
    final response = await http.post(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'from': fromUserId, 'to': toUserId, 'status': 'pending'}),
    );

    return response;
  }

  void _showProfile(BuildContext context, String img, String name) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: EdgeInsets.zero,
        content: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(img, fit: BoxFit.cover),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: CircleAvatar(
                backgroundColor: Colors.black54,
                child: IconButton(
                  icon: const Icon(CupertinoIcons.xmark, color: Colors.white, size: 18),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  GestureDetector(
                    onTap: () => _showProfile(context, widget.img, widget.name),
                    child: Hero(
                      tag: widget.name,
                      child: CircleAvatar(
                        radius: 80,
                        backgroundImage: AssetImage(widget.img),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(widget.name, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text(
                    "Hey, I’m ${widget.name} \nFlutter Developer | Coffee Lover",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: isDark ? Colors.white70 : Colors.grey[700], fontSize: 16),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        onPressed: (_isLoading || currentUserId.isEmpty || status == "pending" || status == "accepted")
                            ? null
                            : () async {
                          setState(() => _isLoading = true);
                          try {
                            final response = await sendRequest(currentUserId, widget.targetUserId);
                            if (response.statusCode == 201) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("Friend request sent to ${widget.name}")),
                              );
                              setState(() {
                                status = "pending";
                              });
                            }
                          } finally {
                            setState(() => _isLoading = false);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: status == "pending" || status == "accepted"
                              ? Colors.grey
                              : Colors.black,
                        ),
                        child: Text(
                          status == "pending"
                              ? "Pending..."
                              : status == "accepted"
                              ? "Friends"
                              : "Request",
                          style: TextStyle(fontSize: 14),
                        ),

                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Posts", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 10),
                        GridView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 5,
                            mainAxisSpacing: 5,
                          ),
                          itemCount: 6,
                          itemBuilder: (context, index) => Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              image: const DecorationImage(
                                image: AssetImage("assets/fy.png"),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 40,
              left: 15,
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Icon(CupertinoIcons.back, size: 28, color: isDark ? Colors.white : Colors.black),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
