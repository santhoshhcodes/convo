import 'dart:convert';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class LoginController extends GetxController {
  var isLoading = false.obs;

  final String loginUrl = "http://localhost:3000/convo/login";

  Future<Map<String, dynamic>?> loginPost(String username, String password) async {
    try {
      isLoading.value = true;
      var response = await http.post(
        Uri.parse(loginUrl),
        headers: {'Content-Type': 'application/json; charset=utf-8'},
        body: jsonEncode({
          'username': username.trim(),
          'password': password.trim(),
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data["user"] != null) {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString("username", data["user"]["username"] ?? "");
        await prefs.setString("phone", data["user"]["phone"] ?? "");
        await prefs.setString("email", data["user"]["email"] ?? "");
        await prefs.setString("dob", data["user"]["dob"] ?? "");
        await prefs.setString("_id", data["user"]["_id"] ?? "");
        return data;
      } else {
        return data;
      }
    } catch (e) {
      return {"error": e.toString()};
    } finally {
      isLoading.value = false;
    }
  }
}
