// import 'dart:convert';
// import 'package:get/get.dart';
// import 'package:intl/intl.dart';
// import 'package:http/http.dart' as http;
// import 'package:flutter/material.dart';
//
// class MessageController extends GetxController {
//   var messages = <Map<String, dynamic>>[].obs;
//
//   // Controller for input field text
//   TextEditingController messageController = TextEditingController();
//
//   // Emoji picker toggle observable (if needed)
//   var showEmojiPicker = false.obs;
//
//   // User IDs should be assigned before using fetch/send methods
//   late String userId;
//   late String receiverId;
//
//   @override
//   void onInit() {
//     super.onInit();
//     // Make sure userId and receiverId are set before fetching messages
//     if (userId.isNotEmpty && receiverId.isNotEmpty) {
//       fetchMessages();
//     } else {
//       print("Warning: userId or receiverId not set on MessageController");
//     }
//   }
//
//   // Fetch chat messages between userId and receiverId from your backend
//   Future<void> fetchMessages() async {
//     try {
//       final url = "http://localhost:3000/convo/message/$userId/$receiverId";
//       var response = await http.get(Uri.parse(url));
//
//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         if (data is List) {
//           // Clear previous messages and assign new ones
//           messages.assignAll(List<Map<String, dynamic>>.from(data));
//         } else {
//           print("Unexpected data format, expected List");
//         }
//       } else {
//         print("Failed to fetch messages with status: ${response.statusCode}");
//       }
//     } catch (err) {
//       print("Error in fetchMessages: $err");
//     }
//   }
//
//   // Send message and append to messages list, then post to backend
//   void sendMessage() {
//     final msg = messageController.text.trim();
//     if (msg.isEmpty) return;
//
//     final currentTime = DateFormat('hh:mm a').format(DateTime.now());
//
//     messages.add({
//       "from": "me",
//       "msg": msg,
//       "time": currentTime,
//       "seen": false,
//     });
//
//     messageController.clear();
//
//     // Post to backend asynchronously (can be a separate method or handled here)
//     postMessageToApi(msg);
//   }
//
// // Example async function to send message to backend API
//   Future<void> postMessageToApi(String msg) async {
//     try {
//       var response = await http.post(
//         Uri.parse("http://localhost:3000/convo/message/send"),
//         headers: {"Content-Type": "application/json"},
//         body: jsonEncode({
//           "sender": userId,
//           "receiver": receiverId,
//           "text": msg,
//         }),
//       );
//
//       if (response.statusCode != 200 && response.statusCode != 201) {
//         print("Failed to send message: ${response.statusCode}");
//       }
//     } catch (e) {
//       print("Error sending message: $e");
//     }
//   }
//
//   // Append emoji to current text input and move cursor to end
//   void addEmoji(String emoji) {
//     final controller = messageController;
//     controller.text += emoji;
//     controller.selection = TextSelection.fromPosition(
//       TextPosition(offset: controller.text.length),
//     );
//   }
//
//   // Clear all messages locally
//   void clearMessages() {
//     messages.clear();
//   }
// }
