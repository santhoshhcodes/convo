import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class MessagePage extends StatefulWidget {
  final String username;
  final String receiverId;
  final String receivername;

  const MessagePage({
    super.key,
    required this.username,
    required this.receiverId,
    required this.receivername,
  });

  @override
  State<MessagePage> createState() => _MessagePageState();
}

class _MessagePageState extends State<MessagePage> {
  List<Map<String, dynamic>> messages = [];
  TextEditingController messageController = TextEditingController();
  bool isLoading = false;
  Timer? timer;

  String currentUserId = "";
  String currentUsername = "";

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
  }

  Future<void> _loadCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    currentUserId = prefs.getString("_id") ?? "";
    currentUsername = prefs.getString("username") ?? widget.username;

    if (kDebugMode) {
      print("Loaded Current User - ID: $currentUserId, Username: $currentUsername");
      print("Receiver - ID: ${widget.receiverId}, Name: ${widget.receivername}");
    }

    await fetchMessages();
    await markMessagesAsSeen();

    timer = Timer.periodic(const Duration(seconds: 3), (_) async {
      await fetchMessages();
      await markMessagesAsSeen();
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    messageController.dispose();
    super.dispose();
  }

  Future<void> markMessagesAsSeen() async {
    if (currentUserId.isEmpty) return;

    try {
      final url = Uri.parse("http://localhost:3000/convo/message/seen/$currentUserId/${widget.receiverId}");
      final response = await http.post(url);

      if (response.statusCode != 200 && kDebugMode) {
        print("Failed to mark messages as seen: ${response.statusCode}");
        print("Response: ${response.body}");
      }
    } catch (e) {
      if (kDebugMode) print("Error marking messages as seen: $e");
    }
  }

  Future<void> fetchMessages() async {
    if (currentUserId.isEmpty) return;
    if (isLoading) return;

    setState(() => isLoading = true);

    try {
      // Make sure the URL matches your backend route exactly
      final url = Uri.parse("http://localhost:3000/convo/messages/$currentUserId/${widget.receiverId}");

      if (kDebugMode) {
        print("=== FETCH MESSAGES REQUEST ===");
        print("URL: $url");
        print("Current User: $currentUserId");
        print("Receiver: ${widget.receiverId}");
      }

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);

        if (kDebugMode) {
          print("=== MESSAGES RESPONSE ===");
          print("Status: ${response.statusCode}");
          print("Number of messages: ${data.length}");
          print("Raw data: $data");
        }

        List<Map<String, dynamic>> fetchedMessages = data.map((message) {
          // Debug each message
          if (kDebugMode) {
            print("Processing message: $message");
            print("Message sender: ${message['sender']}");
            print("Current user: $currentUserId");
            print("Is from me: ${message['sender'] == currentUserId}");
          }

          bool isFromMe = message['sender'] == currentUserId;

          // Handle timestamp safely
          String formattedTime;
          try {
            DateTime messageTime = DateTime.parse(message['createdAt'] ?? DateTime.now().toIso8601String());
            formattedTime = DateFormat('hh:mm a').format(messageTime);
          } catch (e) {
            formattedTime = DateFormat('hh:mm a').format(DateTime.now());
          }

          return {
            'from': isFromMe,
            'text': message['text']?.toString() ?? '',
            'time': formattedTime,
            'seen': message['seen'] ?? false,
            'createdAt': message['createdAt'] ?? DateTime.now().toIso8601String(),
            'sender': message['sender'],
            'receiver': message['receiver'],
            'id': message['_id'] ?? '', // Add message ID for better tracking
          };
        }).toList();

        if (kDebugMode) {
          print("=== PROCESSED MESSAGES ===");
          print("Total processed: ${fetchedMessages.length}");
          print("Messages list: $fetchedMessages");
        }

        // Sort by creation time (oldest first)
        fetchedMessages.sort((a, b) =>
            DateTime.parse(a['createdAt']).compareTo(DateTime.parse(b['createdAt'])));

        // Update state only if messages have changed
        if (mounted) {
          setState(() {
            messages = fetchedMessages;
          });
        }

        if (kDebugMode) {
          print("=== FINAL MESSAGES STATE ===");
          print("UI messages count: ${messages.length}");
        }

      } else {
        if (kDebugMode) {
          print("=== FETCH MESSAGES ERROR ===");
          print("Status: ${response.statusCode}");
          print("Body: ${response.body}");
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Failed to load messages: ${response.statusCode}"),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print("=== FETCH MESSAGES EXCEPTION ===");
        print("Error: $e");
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error loading messages: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }
  Future<void> sendMessage() async {
    final text = messageController.text.trim();
    if (text.isEmpty || currentUserId.isEmpty) return;

    final currentTime = DateFormat('hh:mm a').format(DateTime.now());
    final newMessage = {
      "from": true, // true means from current user
      "text": text,
      "time": currentTime,
      "seen": false,
      "createdAt": DateTime.now().toIso8601String(),
      "sender": currentUserId,
      "receiver": widget.receiverId,
    };

    // Optimistically add message to UI
    setState(() {
      messages.add(newMessage);
      messageController.clear();
    });

    try {
      final response = await http.post(
        Uri.parse("http://localhost:3000/convo/message/send"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "username": currentUsername,
          "receivername": widget.receivername,
          "sender": currentUserId,
          "receiver": widget.receiverId,
          "text": text,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (kDebugMode) {
          print("Message sent successfully");
          print("Server response: ${response.body}");
        }
        // Refresh messages to get the actual saved message from server
        await fetchMessages();
      } else {
        if (kDebugMode) {
          print("Failed to send message: ${response.statusCode}");
          print("Error: ${response.body}");
        }
        // Show error to user
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Failed to send message: ${response.statusCode}"),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (kDebugMode) print("Error sending message: $e");
      // Show error to user
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error sending message: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void clearMessages() {
    // This only clears the UI, not the database
    setState(() => messages.clear());
    if (kDebugMode) {
      print("Messages cleared from UI only");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.receivername),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: clearMessages,
            tooltip: "Clear messages (UI only)",
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: fetchMessages,
            tooltip: "Refresh messages",
          ),
        ],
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
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Column(
        children: [
          // Debug info
          if (kDebugMode)
            Container(
              padding: const EdgeInsets.all(4),
              color: Colors.grey[200],
              child: Row(
                children: [
                  Text(
                    "User: $currentUserId",
                    style: const TextStyle(fontSize: 10),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    "To: ${widget.receiverId}",
                    style: const TextStyle(fontSize: 10),
                  ),
                ],
              ),
            ),

          Expanded(
            child: isLoading && messages.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : messages.isEmpty
                ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    "No messages yet",
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  Text(
                    "Start a conversation!",
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.all(8),
              reverse: true,
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final msg = messages[messages.length - 1 - index];
                final isMe = msg["from"] == true;

                return Align(
                  alignment: isMe
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.symmetric(
                        vertical: 8, horizontal: 12),
                    decoration: BoxDecoration(
                      gradient: isMe
                          ? const LinearGradient(
                          colors: [
                            Color(0xFFDCEDC8),
                            Color(0xFF4CAF50),
                          ])
                          : const LinearGradient(
                          colors: [
                            Color(0xFFE0E0E0),
                            Color(0xFF9E9E9E),
                          ]),
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(20),
                        topRight: const Radius.circular(20),
                        bottomLeft: Radius.circular(isMe ? 20 : 0),
                        bottomRight: Radius.circular(isMe ? 0 : 20),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: isMe
                          ? CrossAxisAlignment.end
                          : CrossAxisAlignment.start,
                      children: [
                        Text(
                          msg["text"]?.toString() ?? '',
                          style: TextStyle(
                              color: isMe ? Colors.black : Colors.black87,
                              fontSize: 16),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isMe)
                              Icon(
                                msg["seen"] == true
                                    ? Icons.done_all
                                    : Icons.done,
                                size: 14,
                                color: msg["seen"] == true
                                    ? Colors.blue
                                    : Colors.grey,
                              ),
                            const SizedBox(width: 4),
                            Text(
                              msg["time"]?.toString() ?? '',
                              style: TextStyle(
                                  color: isMe ? Colors.black54 : Colors.grey.shade700,
                                  fontSize: 10),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: messageController,
                    decoration: InputDecoration(
                      hintText: "Type a message...",
                      border: const OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(30)),
                        borderSide: BorderSide.none,
                      ),
                      fillColor: Colors.white,
                      filled: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                      suffixIcon: messages.isEmpty ? null : IconButton(
                        icon: const Icon(Icons.info_outline, size: 16),
                        onPressed: () {
                          if (kDebugMode) {
                            print("Total messages: ${messages.length}");
                            print("Last message: ${messages.isNotEmpty ? messages.last : 'None'}");
                          }
                        },
                      ),
                    ),
                    onSubmitted: (_) => sendMessage(),
                  ),
                ),
                const SizedBox(width: 6),
                CircleAvatar(
                  backgroundColor: Colors.teal,
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white),
                    onPressed: sendMessage,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}