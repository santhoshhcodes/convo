// screens/post_feed_screen.dart
import 'package:chatapp/post/postScreen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../Controller/modelPost.dart';
import '../Controller/postController.dart';

class PostFeedScreen extends StatelessWidget {
  final PostController postController = Get.put(PostController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Posts'),
        actions: [
          IconButton(
            icon: Icon(Icons.add),
            onPressed: () => Get.to(CreatePostScreen()),
          ),
        ],
      ),
      body: Obx(() {
        if (postController.isLoading.value) {
          return Center(child: CircularProgressIndicator());
        }

        return RefreshIndicator(
          onRefresh: () => postController.loadPosts(),
          child: ListView.builder(
            itemCount: postController.posts.length,
            itemBuilder: (context, index) {
              final post = postController.posts[index];
              return PostCard(post: post);
            },
          ),
        );
      }),
    );
  }
}

class PostCard extends StatelessWidget {
  final Post post;

  const PostCard({Key? key, required this.post}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.all(8),
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User info
            Row(
              children: [
                CircleAvatar(
                  child: Text(post.username[0]),
                ),
                SizedBox(width: 8),
                Text(post.username, style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            SizedBox(height: 8),

            // Post content
            Text(post.content),
            SizedBox(height: 8),

            // Post image
            if (post.hasImage)
              Image.network(post.image!, height: 200, width: double.infinity, fit: BoxFit.cover),

            // Like and comment counts
            Row(
              children: [
                Text('${post.likes.length} likes'),
                SizedBox(width: 16),
                Text('${post.comments.length} comments'),
              ],
            ),
            SizedBox(height: 8),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: () => Get.find<PostController>().toggleLike(post.id),
                    icon: Icon(Icons.thumb_up, size: 20),
                    label: Text('Like'),
                  ),
                ),
                Expanded(
                  child: TextButton.icon(
                    onPressed: () => _showComments(context, post),
                    icon: Icon(Icons.comment, size: 20),
                    label: Text('Comment'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showComments(BuildContext context, Post post) {
    final commentController = TextEditingController();

    showModalBottomSheet(
      context: context,
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.all(16),
              child: Text('Comments (${post.comments.length})',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: post.comments.length,
                itemBuilder: (context, index) {
                  final comment = post.comments[index];
                  return ListTile(
                    leading: CircleAvatar(child: Text(comment.username[0])),
                    title: Text(comment.username),
                    subtitle: Text(comment.text),
                  );
                },
              ),
            ),
            Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: commentController,
                      decoration: InputDecoration(hintText: 'Write a comment...'),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.send),
                    onPressed: () {
                      if (commentController.text.isNotEmpty) {
                        Get.find<PostController>().addComment(post.id, commentController.text);
                        commentController.clear();
                        Get.back();
                      }
                    },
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