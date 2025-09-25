import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ChatController extends GetxController {
  var currentUserId = "".obs;
  var friends = <dynamic>[].obs;
  var requests = <dynamic>[].obs;
  var groups = <dynamic>[].obs;
  var isLoading = false.obs;
  var selectedTab = 0.obs;
  var showSearch = true.obs;
  var searchQuery = "".obs;
  var isSearching = false.obs;

  @override
  void onInit() {
    super.onInit();
    initialize();
  }

  Future<void> initialize() async {
    isLoading.value = true;
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? id = prefs.getString("_id");
      if (id != null && id.isNotEmpty) {
        currentUserId.value = id;
        await fetchData();
      }
    } catch (e) {
      print("Initialization error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<List<dynamic>> getRequests(String userId) async {
    try {
      final url = 'http://localhost:3000/convo/getRequests?userId=$userId';
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to load requests: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<List<dynamic>> getGroups(String userId) async {
    try {
      final url = 'http://localhost:3000/convo/groups?userId=$userId';
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return []; // Return empty list if no groups
      }
    } catch (e) {
      return []; // Return empty list on error
    }
  }

  Future<void> fetchData() async {
    isLoading.value = true;
    try {
      final fetched = await getRequests(currentUserId.value);
      final fetchedGroups = await getGroups(currentUserId.value);

      friends.value = fetched
          .where((req) => req['status'] == 'accepted')
          .toList();
      requests.value = fetched
          .where((req) => req['status'] == 'pending')
          .toList();
      groups.value = fetchedGroups;
    } catch (e) {
      print("Fetch data error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> patchRequest(String requestId, String status) async {
    try {
      final url = 'http://localhost:3000/convo/patchRequest';
      final response = await http.patch(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'requestId': requestId, 'status': status}),
      );

      if (response.statusCode == 200) {
        if (status == 'accepted') {
          var req = requests.firstWhereOrNull((r) => r['_id'] == requestId);
          if (req != null) {
            req['status'] = 'accepted';
            friends.insert(0, req);
            requests.removeWhere((r) => r['_id'] == requestId);
          }
        } else if (status == 'rejected') {
          requests.removeWhere((r) => r['_id'] == requestId);
        }
        update();
      }
    } catch (e) {
      print("Patch request error: $e");
    }
  }

  // Search functionality
  List<dynamic> get filteredFriends {
    if (searchQuery.isEmpty) return friends;
    return friends.where((friend) {
      final username = friend['from']?['username']?.toString().toLowerCase() ?? '';
      return username.contains(searchQuery.toLowerCase());
    }).toList();
  }

  List<dynamic> get filteredGroups {
    if (searchQuery.isEmpty) return groups;
    return groups.where((group) {
      final groupName = group['name']?.toString().toLowerCase() ?? '';
      return groupName.contains(searchQuery.toLowerCase());
    }).toList();
  }

  void changeTab(int tabIndex) {
    selectedTab.value = tabIndex;
    searchQuery.value = ""; // Clear search when changing tabs
    showSearch.value = true; // Reset search UI
  }

  void toggleSearch() => showSearch.toggle();

  void updateSearchQuery(String query) => searchQuery.value = query;

  void clearSearch() {
    searchQuery.value = "";
    showSearch.value = true;
  }
}