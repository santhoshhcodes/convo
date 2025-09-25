// screens/create_post_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../Controller/postController.dart';


class CreatePostScreen extends StatelessWidget {
  final TextEditingController _controller = TextEditingController();
  final PostController postController = Get.find<PostController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Create Post'),
        actions: [
          TextButton(
            onPressed: _controller.text.isEmpty ? null : _createPost,
            child: Text('POST', style: TextStyle(color: Colors.blue)),
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: "What's on your mind?",
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 20),
            Text('${_controller.text.length}/500'),
          ],
        ),
      ),
    );
  }

  void _createPost() {
    if (_controller.text.isNotEmpty) {
      postController.createPost(_controller.text);
      Get.back();
    }
  }
}