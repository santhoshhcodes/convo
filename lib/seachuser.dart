import 'dart:convert';
import 'package:chatapp/friends.dart';
import 'package:chatapp/provider/themeProvider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class SearchUser extends StatefulWidget {
  const SearchUser({super.key});

  @override
  State<SearchUser> createState() => _SearchUserState();
}

class _SearchUserState extends State<SearchUser> {
  TextEditingController searchController = TextEditingController();
  List<FR> profile = [];
  List<FR> filteredProfile = [];
  bool isLoading = true;
  bool isError = false;
  bool _isLoading = false;

  String currentUserId = "";

  @override
  void initState() {
    super.initState();
    getUserDetails().then((details) {
      setState(() {
        currentUserId = details["_id"] ?? "";
      });
      fetchUsers();
    });
  }
  Future<Map<String, dynamic>> getUserDetails() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? id = prefs.getString("_id");
    if (id != null && id.isNotEmpty) {
      return {"_id": id};
    }
    return {};
  }


  Future<http.Response> sendRequest(String UserId, String toUserId) async {
    if (UserId.isEmpty || toUserId.isEmpty) {
      print("Invalid IDs: from=$UserId, to=$toUserId");
      throw Exception("Invalid user IDs");
    }

    const String url = 'http://localhost:3000/convo/postRequest'; // use your IP here
    print("Sending request from $UserId to $toUserId");

    final response = await http.post(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'from': UserId,
        'to': toUserId,
        'status': 'pending', // set explicitly
      }),
    );

    print("Response: ${response.statusCode} ${response.body}");
    return response;
  }



  Future<void> fetchUsers() async {
    try {

      final response =
      await http.get(Uri.parse("http://localhost:3000/convo/getAll"));
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body) as List;
        profile = data.map((e) => FR(
          e['img'],
          e['username'],
          e['_id'],
       e['status'] ?? "",
        )).toList();
        filteredProfile = List.from(profile);

        setState(() {
          isError = false;
          isLoading = false;
        });
      } else {
        setState(() {
          isError = true;
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        isError = true;
        isLoading = false;
      });
    }
  }

  void searchUser(String query) {
    if (query.isEmpty) {
      setState(() {
        filteredProfile = List.from(profile);
      });
      return;
    }

    final results = profile
        .where(
            (user) => user.username!.toLowerCase().contains(query.toLowerCase()))
        .toList();
    setState(() {
      filteredProfile = results;
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context);
    bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : isError
          ? Center(child: Text("Something went wrong"))
          : SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF136a8a), Color(0xFF267871)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Search Your Friends...",
                    style: TextStyle(fontSize: 24, color: Colors.white),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withOpacity(0.1)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: TextField(
                      controller: searchController,
                      onChanged: searchUser,
                      style:
                      TextStyle(color: isDark ? Colors.white : Colors.black),
                      decoration: InputDecoration(
                        prefixIcon: Icon(Icons.search,
                            color: isDark ? Colors.white : Colors.grey),
                        hintText: "Search",
                        hintStyle: TextStyle(
                            color: isDark ? Colors.white70 : Colors.grey),
                        border: InputBorder.none,
                        contentPadding:
                        const EdgeInsets.symmetric(vertical: 15),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text("For Your Suggestion"),
              ),
            ),
            Expanded(
              child: filteredProfile.isEmpty
                  ? Center(
                child: Text(
                  "No Users Found",
                  style: TextStyle(
                    color: isDark ? Colors.white70 : Colors.black54,
                    fontSize: 16,
                  ),
                ),
              )
                  : GridView.builder(
                padding: const EdgeInsets.all(10),
                gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  childAspectRatio: 0.70,
                  crossAxisSpacing: 5,
                  mainAxisSpacing: 5,
                ),
                itemCount: filteredProfile.length,
                itemBuilder: (BuildContext context, int index) {
                  final user = filteredProfile[index];
                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => Friends(
                            img: user.img ?? "assets/fy.png",
                            name: user.username ?? "",
                            userId: currentUserId,   // logged-in user ID
                            targetUserId: user.userID ?? "",
                            status: user.status,
                          ),
                        ),
                      );
                    },
                    child: Card(
                      child: Column(
                        children: [
                          const SizedBox(height: 5),
                          Container(
                            height: 80,
                            width: 80,
                            decoration: BoxDecoration(
                              image: DecorationImage(
                                image: AssetImage(
                                    user.img ?? "assets/fy.png"),
                                fit: BoxFit.fill,
                              ),
                              shape: BoxShape.circle,
                            ),
                          ),
                          Text(user.username ?? ""),
                          const SizedBox(height: 5),
                          ElevatedButton(
                            onPressed: (_isLoading || currentUserId.isEmpty || user.status == "pending" || user.status == "accepted")
                                ? null
                                : () async {
                              setState(() => _isLoading = true);
                              try {
                                final response = await sendRequest(currentUserId, user.userID ?? "");
                                if (response.statusCode == 201) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text("Friend request sent to ${user.username}")),
                                  );
                                  setState(() {
                                    user.status = "pending";
                                  });
                                }
                              } finally {
                                setState(() => _isLoading = false);
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: user.status == "pending" || user.status == "accepted"
                                  ? Colors.grey
                                  : Colors.black,
                            ),
                            child: Text(
                              user.status == "pending"
                                  ? "Pending..."
                                  : user.status == "accepted"
                                  ? "Friends"
                                  : "Request",
                              style: TextStyle(fontSize: 14),
                            ),

                          )




                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FR {
  String? img;
  String? username;
  String? userID;
  String status;

  FR(this.img, this.username, this.userID, this.status);
}
