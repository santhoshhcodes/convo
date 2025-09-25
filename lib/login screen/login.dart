import 'dart:convert';
import 'package:chatapp/bottom.dart';
import 'package:chatapp/login%20screen/signup.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final _formKey = GlobalKey<FormState>();
  TextEditingController userName = TextEditingController();
  TextEditingController passWord = TextEditingController();
  bool _view = true;
  bool _isLoading = false;


  final String loginUrl = "http://localhost:3000/convo/login";

  Future<Map<String, dynamic>?> loginPost() async {
    try {
      var response = await http.post(
        Uri.parse(loginUrl),
        headers: {'Content-Type': 'application/json; charset=utf-8'},
        body: jsonEncode({
          'username': userName.text.trim(),
          'password': passWord.text.trim(),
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
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final height = size.height;
    final width = size.width;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(), // dismiss keyboard on tap outside
      child: Scaffold(
        resizeToAvoidBottomInset: true, // Allow UI to adjust when keyboard appears
        body: Stack(
          children: [
            Container(
              height: height,
              width: width,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF136a8a), Color(0xFF267871)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              child: Container(
                height: height * 0.16,
                width: width * 0.45,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  borderRadius: BorderRadius.only(
                    bottomRight: Radius.circular(width * 0.40),
                  ),
                ),
                child: Column(
                  children: [
                    SizedBox(height: height * 0.04),
                    Text(
                      "Login",
                      style: GoogleFonts.poppins(
                        fontSize: width * 0.07,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomRight,
              child: Container(
                height: height * 0.90,
                width: width * 0.95,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(width * 0.40),
                  ),
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(height: height * 0.12),
                      Text(
                        "Convo",
                        style: TextStyle(
                          fontSize: width * 0.09,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 1.5,
                        ),
                      ),
                      SizedBox(height: height * 0.01),
                      Text(
                        "Welcome Back!",
                        style: TextStyle(
                          fontSize: width * 0.05,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: height * 0.005),
                      Text(
                        "Connect. Chat. Share.",
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: width * 0.038,
                          letterSpacing: 1.2,
                        ),
                      ),
                      SizedBox(height: height * 0.04),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: width * 0.06,
                          vertical: width * 0.02,
                        ),
                        child: TextFormField(
                          controller: userName,
                          decoration: InputDecoration(
                            hintText: "Username",
                            hintStyle: TextStyle(color: Colors.grey.shade500),
                            prefixIcon: Icon(Icons.person, color: Colors.blueAccent),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: EdgeInsets.symmetric(vertical: 15, horizontal: 10),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Please enter username";
                            }
                            if (value.length < 3) {
                              return "Username must be at least 3 characters";
                            }
                            return null;
                          },
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: width * 0.06,
                          vertical: width * 0.02,
                        ),
                        child: TextFormField(
                          controller: passWord,
                          obscureText: _view,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Please enter password";
                            }
                            if (value.length < 6) {
                              return "Password must be at least 6 characters";
                            }
                            return null;
                          },
                          decoration: InputDecoration(
                            hintText: "Password",
                            hintStyle: TextStyle(color: Colors.grey.shade500),
                            prefixIcon: Icon(Icons.lock, color: Colors.blueAccent),
                            suffixIcon: TextButton(
                              onPressed: () {
                                setState(() {
                                  _view = !_view;
                                });
                              },
                              child: Text(
                                _view ? "show" : "hide",
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: EdgeInsets.symmetric(vertical: 15, horizontal: 10),
                          ),
                        ),
                      ),
                      SizedBox(height: height * 0.02),
                      SizedBox(
                        width: width * 0.45,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue.shade600,
                            elevation: 6,
                            padding: EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                          ),
                          onPressed: _isLoading
                              ? null
                              : () async {
                            if (_formKey.currentState!.validate()) {
                              setState(() {
                                _isLoading = true;
                              });
                              var res = await loginPost();
                              setState(() {
                                _isLoading = false;
                              });
                              if (res != null && res["user"] != null) {
                                Navigator.pushAndRemoveUntil(
                                  context,
                                  MaterialPageRoute(builder: (builder) => bottomNav()),
                                      (Route<dynamic> route) => false,
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(res["message"] ?? "Welcome!!!")),
                                );
                              } else {
                                String errorMsg = res?["error"] ?? res?["message"] ?? "Login failed";
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(errorMsg)),
                                );
                              }
                            }
                          },
                          child: _isLoading
                              ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                              : Text(
                            "Login",
                            style: TextStyle(
                              fontSize: width * 0.04,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: height * 0.03),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Don't have an account?",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: width * 0.04,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (builder) => const Signup()),
                              );
                            },
                            child: Text(
                              "Sign-Up",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: width * 0.045,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Spacer(),
                      Text(
                        "Conversations made simple.",
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: width * 0.04,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 1.2,
                        ),
                      ),
                      SizedBox(height: height * 0.015),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
