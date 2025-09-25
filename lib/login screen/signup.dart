
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
import 'package:chatapp/login%20screen/login.dart';

class Signup extends StatefulWidget {
  const Signup({super.key});

  @override
  State<Signup> createState() => _SignupState();
}

class _SignupState extends State<Signup> {
  final _formKey = GlobalKey<FormState>();
  final ScrollController _scrollController = ScrollController();

  TextEditingController Username = TextEditingController();
  TextEditingController Password = TextEditingController();
  TextEditingController DOB = TextEditingController();
  TextEditingController Email = TextEditingController();
  TextEditingController Gender = TextEditingController();
  TextEditingController phoneController = TextEditingController();

  bool otpSent = false;
  String otp = "";
  bool _view = true;
  bool isOtpVerified = false;

  Future<bool> verifyOtpWithDummy(String otp) async {
    return otp == "123456";
  }

  Future<void> verifyOtp() async {
    if (otp.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a valid 6-digit OTP")),
      );
      return;
    }
    bool verified = await verifyOtpWithDummy(otp);
    if (verified) {
      setState(() {
        isOtpVerified = true;
        otpSent = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("OTP verified! Continue registration.")),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid OTP. Try again.")),
      );
    }
  }

  void sendDummyOtp() {
    if (phoneController.text.trim().length >= 10) {
      setState(() {
        otpSent = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Dummy OTP sent: 123456")),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter a valid phone number")),
      );
    }
  }

  Future<http.Response> userpost() async {
    try {
      var apiRes = await http.post(
        Uri.parse("http://localhost:3000/convo/create"),
        headers: {'Content-Type': 'application/json; charset=utf-8'},
        body: jsonEncode({
          'username': Username.text.trim(),
          'password': Password.text.trim(),
          'dob': DOB.text.trim(),
          'email': Email.text.trim(),
          'gender': Gender.text.trim(),
          'phone': phoneController.text.trim()
        }),
      );
      print("Status: ${apiRes.statusCode}");
      print("Body: ${apiRes.body}");
      return apiRes;
    } catch (e) {
      print("Error: $e");
      throw Exception(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final height = size.height;
    final width = size.width;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          // Background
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

          // Top "Sign Up" banner
          Positioned(
            top: 0,
            right: 0,
            child: Container(
              height: height * 0.16,
              width: width * 0.45,
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.3),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(width * 0.40),
                ),
              ),
              child: Center(
                child: Text(
                  "Sign Up",
                  style: TextStyle(
                    fontSize: width * 0.07,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),

          // Main container with scroll
          Align(
            alignment: Alignment.bottomLeft,
            child: Container(
              height: height * 0.90,
              width: width * 0.95,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(width * 0.40),
                ),
              ),
              child: SafeArea(
                child: Form(
                  key: _formKey,
                  child: Scrollbar(
                    controller: _scrollController,
                    thumbVisibility: true,
                    child: SingleChildScrollView(
                      controller: _scrollController,
                      padding: EdgeInsets.only(
                        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                      ),
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(height: height * 0.08),
                          Text(
                            "Convo",
                            style: TextStyle(
                              fontSize: width * 0.09,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 1.5,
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
                          SizedBox(height: height * 0.02),

                          // ======== PHONE + OTP ========
                          if (!isOtpVerified) ...[
                            if (!otpSent) ...[
                              SizedBox(height: height * 0.08),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: width * 0.06, vertical: width * 0.015),
                                child: TextFormField(
                                  controller: phoneController,
                                  keyboardType: TextInputType.phone,
                                  decoration: InputDecoration(
                                    hintText: 'Enter mobile number',
                                    prefixIcon: const Icon(Icons.phone, color: Colors.blueAccent),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    filled: true,
                                    fillColor: Colors.white,
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter phone number';
                                    }
                                    if (value.length < 10) {
                                      return 'Enter valid phone number';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              SizedBox(height: height * 0.02),
                              SizedBox(
                                width: width * 0.45,
                                child: ElevatedButton(
                                  onPressed: () {
                                    if (_formKey.currentState!.validate()) {
                                      sendDummyOtp();
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blueAccent,
                                    padding: EdgeInsets.symmetric(vertical: height * 0.018),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                  ),
                                  child: Text(
                                    'Send OTP',
                                    style: TextStyle(
                                      fontSize: width * 0.042,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: height * 0.05),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text("Already have an account? ", style: TextStyle(color: Colors.white70, fontSize: width * 0.04)),
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: Text("Log-in", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: width * 0.045)),
                                  ),
                                ],
                              ),
                            ] else ...[
                              SizedBox(height: height * 0.08),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: width * 0.06, vertical: width * 0.015),
                                child: OtpTextField(
                                  numberOfFields: 6,
                                  showFieldAsBox: true,
                                  onCodeChanged: (code) => otp = code,
                                  onSubmit: (code) => otp = code,
                                ),
                              ),
                              SizedBox(height: height * 0.02),
                              SizedBox(
                                width: width * 0.45,
                                child: ElevatedButton(
                                  onPressed: verifyOtp,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blueAccent,
                                    padding: EdgeInsets.symmetric(vertical: height * 0.018),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  child: Text('Verify OTP', style: TextStyle(fontSize: width * 0.042, fontWeight: FontWeight.w600, color: Colors.white)),
                                ),
                              ),
                              SizedBox(height: height * 0.05),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text("Already have an account? ", style: TextStyle(color: Colors.white70, fontSize: width * 0.04)),
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: Text("Log-in", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: width * 0.045)),
                                  ),
                                ],
                              ),
                            ]
                          ],

                          // ======== FORM AFTER OTP ========
                          if (isOtpVerified) ...[
                            // Username
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: width * 0.06, vertical: width * 0.015),
                              child: TextFormField(
                                controller: Username,
                                validator: (value) => value == null || value.isEmpty ? "Please enter username" : null,
                                decoration: InputDecoration(
                                  hintText: "Username",
                                  prefixIcon: const Icon(Icons.person, color: Colors.blueAccent),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                  filled: true,
                                  fillColor: Colors.white,
                                ),
                              ),
                            ),

                            // Password
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: width * 0.06, vertical: width * 0.015),
                              child: TextFormField(
                                controller: Password,
                                obscureText: _view,
                                validator: (value) => value == null || value.isEmpty ? "Please enter password" : null,
                                decoration: InputDecoration(
                                  hintText: "Password",
                                  prefixIcon: const Icon(Icons.lock, color: Colors.blueAccent),
                                  suffixIcon: TextButton(
                                    onPressed: () => setState(() => _view = !_view),
                                    child: Text(_view ? "show" : "hide", style: const TextStyle(color: Colors.black, fontSize: 12)),
                                  ),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                  filled: true,
                                  fillColor: Colors.white,
                                ),
                              ),
                            ),

                            // Email
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: width * 0.06, vertical: width * 0.015),
                              child: TextFormField(
                                controller: Email,
                                validator: (value) => value == null || value.isEmpty ? "Please enter email" : null,
                                decoration: InputDecoration(
                                  hintText: "Email",
                                  prefixIcon: const Icon(Icons.mail, color: Colors.blueAccent),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                  filled: true,
                                  fillColor: Colors.white,
                                ),
                              ),
                            ),

                            // DOB + Gender
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: width * 0.06, vertical: width * 0.015),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      controller: DOB,
                                      readOnly: true,
                                      validator: (value) => value == null || value.isEmpty ? "Please select DOB" : null,
                                      onTap: () async {
                                        DateTime? picked = await showDatePicker(
                                          context: context,
                                          initialDate: DateTime.now(),
                                          firstDate: DateTime(1900),
                                          lastDate: DateTime.now(),
                                        );
                                        if (picked != null) {
                                          setState(() {
                                            DOB.text = "${picked.year}-${picked.month}-${picked.day}";
                                          });
                                        }
                                      },
                                      decoration: InputDecoration(
                                        hintText: "DOB",
                                        prefixIcon: const Icon(Icons.date_range, color: Colors.blueAccent),
                                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                        filled: true,
                                        fillColor: Colors.white,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: width * 0.03),
                                  Expanded(
                                    child: DropdownButtonFormField<String>(
                                      value: Gender.text.isEmpty ? null : Gender.text,
                                      validator: (value) => value == null || value.isEmpty ? "Select gender" : null,
                                      items: ["male", "female"].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                                      onChanged: (val) => setState(() => Gender.text = val!),
                                      decoration: InputDecoration(
                                        hintText: "Gender",
                                        prefixIcon: const Icon(Icons.person, color: Colors.blueAccent),
                                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                        filled: true,
                                        fillColor: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            SizedBox(height: height * 0.02),
                            SizedBox(
                              width: width * 0.45,
                              child: ElevatedButton(
                                onPressed: () async {
                                  if (_formKey.currentState!.validate()) {
                                    try {
                                      var response = await userpost();
                                      var data = jsonDecode(response.body);

                                      if (response.statusCode == 201) {
                                        Navigator.pushReplacement(context, MaterialPageRoute(builder: (builder) => const Login()));
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text(data["message"] ?? "Signup successful")),
                                        );
                                      } else {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text(data["message"] ?? "Something went wrong")),
                                        );
                                      }
                                    } catch (e) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text("Error: $e")),
                                      );
                                    }
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blueAccent,
                                  padding: EdgeInsets.symmetric(vertical: height * 0.018),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                child: Text("Sign Up", style: TextStyle(fontSize: width * 0.042, fontWeight: FontWeight.w600, color: Colors.white)),
                              ),
                            ),
                            SizedBox(height: height * 0.04),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text("Already have an account? ", style: TextStyle(color: Colors.white70, fontSize: width * 0.04)),
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: Text("Log-in", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: width * 0.045)),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

