import 'package:chatapp/friends.dart';
import 'package:chatapp/provider/themeProvider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class Message extends StatefulWidget {
  final String username;

  const Message({super.key, required this.username});

  @override
  State<Message> createState() => _MessageState();
}

class _MessageState extends State<Message> {
  final TextEditingController _messageController = TextEditingController();
  List<Map<String, dynamic>> messages = [
    {"from": "me", "msg": "Hi!", "time": "10:30 AM", "seen": true},
    {"from": "other", "msg": "Hello!", "time": "10:31 AM"},
  ];// Store messages locally

  void sendMessage() {
    String msg = _messageController.text.trim();
    if (msg.isEmpty) return;

    setState(() {
      messages.add({"from": "me", "msg": msg}); // Add to list
      _messageController.clear();
    });

    // Scroll to bottom is optional
    // _scrollController.animateTo(...);
  }
  List<Map<String, dynamic>> message = [
    {"from": "me", "msg": "Hi!", "time": "10:30 AM", "seen": true},
    {"from": "other", "msg": "Hello!", "time": "10:31 AM"},
  ];


  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context);
    bool isDark = Theme.of(context).brightness == Brightness.dark;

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
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
        ),
        title: Text(widget.username,
            style: const TextStyle(color: Colors.white)),
        actions: [
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, child) {
              bool isDark = themeProvider.isDarkMode;
              return PopupMenuButton<int>(
                color: isDark ? Colors.grey[900] : Colors.white,
                icon: const Icon(Icons.menu_outlined, color: Colors.white),
                onSelected: (value) {
                  if (value == 1) {
                    // Navigator.push(
                    //   context,
                    //   MaterialPageRoute(
                    //     builder: (builder) => Friends(
                    //
                    //       img: "assets/fy.png", // Dummy image
                    //       name: widget.username,
                    //       userId: ,
                    //     ),
                    //   ),
                    // );
                  } else if (value == 2) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("User Blocked")),
                    );
                  } else if (value == 3) {
                    setState(() {
                      messages.clear(); // Clear messages
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Chat Cleared")),
                    );
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 1,
                    child: Row(
                      children: [
                        Icon(Icons.person, size: 20,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                        SizedBox(width: 8),
                        Text("View Profile"),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 2,
                    child: Row(
                      children: [
                        Icon(Icons.block, size: 20,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                        SizedBox(width: 8),
                        Text("Block"),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 3,
                    child: Row(
                      children: [
                        Icon(Icons.delete, size: 20,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                        SizedBox(width: 8),
                        Text("Clear Chat"),
                      ],
                    ),
                  ),
                ],
              );
            },
          )
        ],
      ),

      // BODY BACKGROUND
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [Colors.black, Colors.grey]
                : [Colors.white, Colors.grey],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [

            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(8),
                itemCount: messages.length,
                reverse: true, // New messages appear at bottom
                itemBuilder: (context, index) {
                  final message = messages[messages.length - 1 - index]; // reverse order
                  bool isMe = message["from"] == "me";

                  return Align(
                    alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                      decoration: BoxDecoration(
                        gradient: isMe
                            ? LinearGradient(
                            colors: [Colors.cyan.shade100, Colors.teal.shade300])
                            : LinearGradient(
                            colors: [Colors.grey.shade300, Colors.grey.shade400]),
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(20),
                          topRight: Radius.circular(20),
                          bottomLeft: Radius.circular(isMe ? 20 : 0),
                          bottomRight: Radius.circular(isMe ? 0 : 20),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment:
                        isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                        children: [
                          Text(
                            message["msg"]!,
                            style: TextStyle(
                              color: isMe ? Colors.black : Colors.black87,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                message["time"] ?? "", // store time as string
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 10,
                                ),
                              ),
                              const SizedBox(width: 4),
                              if (isMe)
                                Icon(
                                  message["seen"] == true
                                      ? Icons.done_all
                                      : Icons.done,
                                  size: 14,
                                  color: message["seen"] == true
                                      ? Colors.blue
                                      : Colors.grey,
                                ),
                            ],
                          )
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),



            Padding(
              padding:  EdgeInsets.all(8.0),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding:  EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.grey[850] : Colors.white, // WhatsApp style
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            offset: Offset(0, 2),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: Row(
                        children: [

                          IconButton(
                            icon: Icon(Icons.emoji_emotions_outlined,
                                color: isDark ? Colors.white70 : Colors.grey[700]),
                            onPressed: () {},
                          ),

                           SizedBox(width: 6),


                          Expanded(
                            child: TextFormField(
                              controller: _messageController,
                              style:
                              TextStyle(color: isDark ? Colors.white : Colors.black87),
                              decoration: InputDecoration(
                                hintText: "Type a message...",
                                border: InputBorder.none,
                                hintStyle: TextStyle(
                                    color: isDark ? Colors.white54 : Colors.grey),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                   SizedBox(width: 6),


                  Container(
                    padding:  EdgeInsets.symmetric(horizontal: 5, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.cyan[600], // WhatsApp-style green
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon:  Icon(Icons.send, color: Colors.white),
                      onPressed: sendMessage,
                      splashRadius: 25,
                    ),
                  ),
                ],
              ),
            ),


          ],
        ),
      ),
    );
  }
}
