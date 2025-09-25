// controllers/post_controller.dart
import 'dart:convert';

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:http/http.dart' as http;

import 'modelPost.dart';



class PostController extends GetxController {
  var posts = <Post>[].obs;
  var isLoading = false.obs;

  final String baseUrl = 'http://localhost:3000';

  @override
  void onInit() {
    loadPosts();
    super.onInit();
  }

  Future<void> loadPosts() async {
    isLoading.value = true;
    try {
      final response = await http.get(Uri.parse('$baseUrl/posts'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        posts.value = (data['posts'] as List).map((p) => Post.fromJson(p)).toList();
      }
    } catch (e) {
      print('Error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> createPost(String content) async {
    final prefs = await SharedPreferences.getInstance();
    final username = prefs.getString('username') ?? 'User';

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/posts/create'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'content': content,
        }),
      );

      if (response.statusCode == 201) {
        loadPosts(); // Reload posts
      }
    } catch (e) {
      print('Error: $e');
    }
  }

  Future<void> toggleLike(String postId) async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('_id');
    if (userId == null) return;

    try {
      await http.post(
        Uri.parse('$baseUrl/posts/like'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'postId': postId,
          'userId': userId,
        }),
      );
      loadPosts(); // Reload to get updated likes
    } catch (e) {
      print('Error: $e');
    }
  }

  Future<void> addComment(String postId, String text) async {
    final prefs = await SharedPreferences.getInstance();
    final username = prefs.getString('username') ?? 'User';

    try {
      await http.post(
        Uri.parse('$baseUrl/posts/comment'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'postId': postId,
          'username': username,
          'comment': text,
        }),
      );
      loadPosts(); // Reload to get updated comments
    } catch (e) {
      print('Error: $e');
    }
  }
}