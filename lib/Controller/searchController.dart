

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class FR {
  String? img;
  String? username;
  String? userID;
  String status;

  FR(this.img, this.username, this.userID, this.status);
}


class SearchUserController extends GetxController {
  var profile = <FR>[].obs;
  var filteredProfile = <FR>[].obs;
  var isLoading = true.obs;
  var isError = false.obs;
  var isRequestLoading = false.obs;

  String currentUserId = "";

  TextEditingController searchController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    getUserDetails().then((details) {
      currentUserId = details["_id"] ?? "";
      fetchUsers();
    });
  }


  Future<Map<String, String>> getUserDetails() async {
    await Future.delayed(Duration(milliseconds: 500));
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return {
      "username": prefs.getString("username") ?? "",
      "phone": prefs.getString("phone") ?? "",
      "email": prefs.getString("email") ?? "",
      "dob" : prefs.getString("dob") ?? "",
      "_id" : prefs.getString("_id") ?? "",

    };

  }

  Future<void> fetchUsers() async {
    try {
      isLoading.value = true;
      final response = await http.get(Uri.parse("http://localhost:3000/convo/getUsersWithRequests/$currentUserId"));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as List;
        profile.value = data
            .map((e) => FR(e['img'], e['username'], e['_id'], e['status'] ?? ""))
            .toList();
        filteredProfile.value = profile;
        isError.value = false;
      } else {
        isError.value = true;
      }
    } catch (e) {
      isError.value = true;
    } finally {
      isLoading.value = false;
    }
  }

  void searchUser(String query) {
    if (query.isEmpty) {
      filteredProfile.value = profile;
    } else {
      filteredProfile.value = profile
          .where((user) =>
          user.username!.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
  }

  Future<void> sendRequest(String toUserId) async {
    if (currentUserId.isEmpty || toUserId.isEmpty) return;

    isRequestLoading.value = true;
    try {
      final response = await http.post(
        Uri.parse('http://localhost:3000/convo/postRequest'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'from': currentUserId,
          'to': toUserId,
          'status': 'pending',
        }),
      );
      if (response.statusCode == 201) {
        int index = profile.indexWhere((u) => u.userID == toUserId);
        if (index != -1) {
          profile[index].status = "pending";
          profile.refresh();
          filteredProfile.refresh();
          Get.snackbar("Success", "Friend request sent to ${profile[index].username}");
        }
      }
    } finally {
      isRequestLoading.value = false;
    }
  }
}
