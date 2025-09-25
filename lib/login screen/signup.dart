import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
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
  bool isOtpVerified = false;
  bool _view = true;

  // Custom OTP controllers for 6 digits
  final List<TextEditingController> otpControllers = List.generate(
    6,
    (_) => TextEditingController(),
  );

  String get enteredOtp => otpControllers.map((c) => c.text).join();

  // Generate 6-digit random OTP
  String generateRandomOtp() {
    final random = Random();
    String otp = '';
    for (int i = 0; i < 6; i++) {
      otp += random.nextInt(10).toString();
    }
    return otp;
  }

  // Fill OTP controllers with generated OTP digits
  void fillOtp(String otp) {
    for (int i = 0; i < otp.length && i < otpControllers.length; i++) {
      otpControllers[i].text = otp[i];
    }
  }

  void sendDummyOtp() {
    if (phoneController.text.trim().length >= 10) {
      String generatedOtp = generateRandomOtp();

      setState(() {
        otpSent = true;
        fillOtp(generatedOtp);
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Dummy OTP sent: $generatedOtp")));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter a valid phone number")),
      );
    }
  }

  Future<bool> verifyOtpWithDummy(String otp) async {
    return otp == enteredOtp;
  }

  Future<void> verifyOtp() async {
    final otp = enteredOtp;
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
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("OTP verified! Continue registration.")),
      );
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Invalid OTP. Try again.")));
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
          'phone': phoneController.text.trim(),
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
  void dispose() {
    otpControllers.forEach((c) => c.dispose());
    Username.dispose();
    Password.dispose();
    DOB.dispose();
    Email.dispose();
    Gender.dispose();
    phoneController.dispose();
    super.dispose();
  }

  Widget buildOtpFields() {
    final width = MediaQuery.of(context).size.width;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(6, (index) {
        return Container(
          width: width * 0.10,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          child: TextField(
            controller: otpControllers[index],
            keyboardType: TextInputType.number,
            maxLength: 1,
            textAlign: TextAlign.center,
            decoration: const InputDecoration(
              counterText: "",
              border: OutlineInputBorder(),

              labelStyle: TextStyle(color: Colors.grey),
              // default label color
              floatingLabelStyle: TextStyle(color: Colors.white),

              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(
                  color: Colors.grey,
                ), // default border color
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(
                  color: Colors.white,
                ), // border when focused
              ),
              errorBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.red), // border on error
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderSide: BorderSide(
                  color: Colors.redAccent,
                ), // border on focused error
              ),
              filled: true,
              fillColor: Colors.transparent,
            ),
            onChanged: (value) {
              if (value.isNotEmpty && index < 5) {
                FocusScope.of(context).nextFocus();
              } else if (value.isEmpty && index > 0) {
                FocusScope.of(context).previousFocus();
              }
            },
          ),
        );
      }),
    );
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

                          SizedBox(height: height * 0.005),

                          if (!isOtpVerified) ...[
                            if (!otpSent) ...[
                              Text(
                                "Convo need to verify Your phone number",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: width * 0.030,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              SizedBox(height: height * 0.02),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: width * 0.06,
                                  vertical: width * 0.015,
                                ),
                                child: TextFormField(
                                  controller: phoneController,
                                  keyboardType: TextInputType.phone,
                                  decoration: InputDecoration(
                                    hintText: '',
                                    labelText: 'Mobile Number',
                                    labelStyle: TextStyle(color: Colors.grey),
                                    floatingLabelStyle: TextStyle(
                                      color: Colors.white,
                                    ),
                                    prefixText: '+91 ',
                                    // default prefix
                                    prefixIcon: const Icon(
                                      Icons.phone,
                                      color: Colors.black,
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                        color: Colors.grey,
                                      ),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                        color: Colors.white,
                                      ),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    errorBorder: OutlineInputBorder(
                                      borderSide: BorderSide(color: Colors.red),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    focusedErrorBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                        color: Colors.redAccent,
                                      ),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    filled: true,
                                    fillColor: Colors.transparent,
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter phone number';
                                    }

                                    // Regex for Indian mobile numbers (10 digits, starting with 6-9)
                                    final regex = RegExp(r'^[6-9]\d{9}$');
                                    if (!regex.hasMatch(value)) {
                                      return 'Enter valid 10-digit mobile number';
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
                                    backgroundColor: Colors.green.shade300,
                                    elevation: 6,
                                    padding: EdgeInsets.symmetric(vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(15),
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
                                  Text(
                                    "Already have an account? ",
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: width * 0.04,
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: Text(
                                      "Log-in",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: width * 0.045,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ] else ...[
                              Text(
                                "OTP Verification its automatically verify",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: width * 0.030,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              SizedBox(height: height * 0.02),

                              buildOtpFields(),

                              SizedBox(height: height * 0.02),
                              SizedBox(
                                width: width * 0.45,
                                child: ElevatedButton(
                                  onPressed: verifyOtp,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green.shade300,
                                    elevation: 6,
                                    padding: EdgeInsets.symmetric(vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                  ),
                                  child: Text(
                                    'Verify OTP',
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
                                  Text(
                                    "Already have an account? ",
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: width * 0.04,
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: Text(
                                      "Log-in",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: width * 0.045,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],

                          // ======== FORM AFTER OTP ========
                          if (isOtpVerified) ...[
                            Text(
                              "Provide the info below to create your account!",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: width * 0.030,
                                letterSpacing: 1.2,
                              ),
                            ),
                            SizedBox(height: height * 0.02),
                            // Username
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: width * 0.06,
                                vertical: width * 0.015,
                              ),
                              child: TextFormField(
                                controller: Username,
                                validator: (value) =>
                                    value == null || value.isEmpty
                                    ? "Please enter username"
                                    : null,
                                decoration: InputDecoration(
                                  labelText: "Username",
                                  hintText: "Enter the  username",
                                  hintStyle: TextStyle(
                                    color: Colors.grey.shade500,
                                  ),
                                  labelStyle: TextStyle(color: Colors.grey),
                                  // default label color
                                  floatingLabelStyle: TextStyle(
                                    color: Colors.white,
                                  ),

                                  enabledBorder: OutlineInputBorder(
                                    borderSide: BorderSide(color: Colors.grey),
                                    // default border color
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderSide: BorderSide(color: Colors.white),
                                    // border when focused
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  errorBorder: OutlineInputBorder(
                                    borderSide: BorderSide(color: Colors.red),
                                    // border on error
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  focusedErrorBorder: OutlineInputBorder(
                                    borderSide: BorderSide(
                                      color: Colors.redAccent,
                                    ),
                                    // border on focused error
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  filled: true,
                                  fillColor: Colors.transparent,
                                  prefixIcon: const Icon(
                                    Icons.person,
                                    color: Colors.black,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                            ),

                            // Password
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: width * 0.06,
                                vertical: width * 0.015,
                              ),
                              child: TextFormField(
                                controller: Password,
                                obscureText: _view,
                                validator: (value) =>
                                    value == null || value.isEmpty
                                    ? "Please enter password"
                                    : null,
                                decoration: InputDecoration(
                                  hintText: "Enter the Password",
                                  labelText: "Password",
                                  prefixIcon: const Icon(
                                    Icons.lock,
                                    color: Colors.black,
                                  ),
                                  suffixIcon: TextButton(
                                    onPressed: () =>
                                        setState(() => _view = !_view),
                                    child: Text(
                                      _view ? "show" : "hide",
                                      style: const TextStyle(
                                        color: Colors.black,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  hintStyle: TextStyle(
                                    color: Colors.grey.shade500,
                                  ),
                                  labelStyle: TextStyle(color: Colors.grey),
                                  // default label color
                                  floatingLabelStyle: TextStyle(
                                    color: Colors.white,
                                  ),

                                  enabledBorder: OutlineInputBorder(
                                    borderSide: BorderSide(color: Colors.grey),
                                    // default border color
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderSide: BorderSide(color: Colors.white),
                                    // border when focused
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  errorBorder: OutlineInputBorder(
                                    borderSide: BorderSide(color: Colors.red),
                                    // border on error
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  focusedErrorBorder: OutlineInputBorder(
                                    borderSide: BorderSide(
                                      color: Colors.redAccent,
                                    ),
                                    // border on focused error
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  filled: true,
                                  fillColor: Colors.transparent,
                                ),
                              ),
                            ),

                            // Email
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: width * 0.06,
                                vertical: width * 0.015,
                              ),
                              child: TextFormField(
                                controller: Email,
                                validator: (value) =>
                                    value == null || value.isEmpty
                                    ? "Please enter email"
                                    : null,
                                decoration: InputDecoration(
                                  hintText: "Enter the Email",
                                  labelText: "Email",
                                  prefixIcon: const Icon(
                                    Icons.mail,
                                    color: Colors.black,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  hintStyle: TextStyle(
                                    color: Colors.grey.shade500,
                                  ),
                                  labelStyle: TextStyle(color: Colors.grey),
                                  // default label color
                                  floatingLabelStyle: TextStyle(
                                    color: Colors.white,
                                  ),

                                  enabledBorder: OutlineInputBorder(
                                    borderSide: BorderSide(color: Colors.grey),
                                    // default border color
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderSide: BorderSide(color: Colors.white),
                                    // border when focused
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  errorBorder: OutlineInputBorder(
                                    borderSide: BorderSide(color: Colors.red),
                                    // border on error
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  focusedErrorBorder: OutlineInputBorder(
                                    borderSide: BorderSide(
                                      color: Colors.redAccent,
                                    ),
                                    // border on focused error
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  filled: true,
                                  fillColor: Colors.transparent,
                                ),
                              ),
                            ),

                            // DOB + Gender
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: width * 0.06,
                                vertical: width * 0.015,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      controller: DOB,
                                      readOnly: true,
                                      validator: (value) =>
                                          value == null || value.isEmpty
                                          ? "Please select DOB"
                                          : null,
                                      onTap: () async {
                                        DateTime? picked = await showDatePicker(
                                          context: context,
                                          initialDate: DateTime.now(),
                                          firstDate: DateTime(1900),
                                          lastDate: DateTime.now(),
                                        );
                                        if (picked != null) {
                                          setState(() {
                                            DOB.text =
                                                "${picked.year}-${picked.month}-${picked.day}";
                                          });
                                        }
                                      },
                                      decoration: InputDecoration(
                                        hintText: "DOB",
                                        prefixIcon: const Icon(
                                          Icons.date_range,
                                          color: Colors.black,
                                        ),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        hintStyle: TextStyle(
                                          color: Colors.grey.shade500,
                                        ),
                                        labelStyle: TextStyle(
                                          color: Colors.grey,
                                        ),
                                        // default label color
                                        floatingLabelStyle: TextStyle(
                                          color: Colors.white,
                                        ),

                                        enabledBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: Colors.grey,
                                          ),
                                          // default border color
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: Colors.white,
                                          ),
                                          // border when focused
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        errorBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: Colors.red,
                                          ),
                                          // border on error
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        focusedErrorBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: Colors.redAccent,
                                          ),
                                          // border on focused error
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        filled: true,
                                        fillColor: Colors.transparent,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: width * 0.03),
                                  Expanded(
                                    child: DropdownButtonFormField<String>(
                                      value: Gender.text.isEmpty
                                          ? null
                                          : Gender.text,
                                      validator: (value) =>
                                          value == null || value.isEmpty
                                          ? "Select gender"
                                          : null,
                                      items: ["male", "female"]
                                          .map(
                                            (g) => DropdownMenuItem(
                                              value: g,
                                              child: Text(g),
                                            ),
                                          )
                                          .toList(),
                                      onChanged: (val) =>
                                          setState(() => Gender.text = val!),
                                      decoration: InputDecoration(
                                        hintText: "Gender",
                                        prefixIcon: const Icon(
                                          Icons.person,
                                          color: Colors.black,
                                        ),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        hintStyle: TextStyle(
                                          color: Colors.grey.shade500,
                                        ),
                                        labelStyle: TextStyle(
                                          color: Colors.grey,
                                        ),
                                        // default label color
                                        floatingLabelStyle: TextStyle(
                                          color: Colors.white,
                                        ),

                                        enabledBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: Colors.grey,
                                          ),
                                          // default border color
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: Colors.white,
                                          ),
                                          // border when focused
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        errorBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: Colors.red,
                                          ),
                                          // border on error
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        focusedErrorBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: Colors.redAccent,
                                          ),
                                          // border on focused error
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        filled: true,
                                        fillColor: Colors.transparent,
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
                                        Navigator.pushReplacement(
                                          context,
                                          MaterialPageRoute(
                                            builder: (builder) => const Login(),
                                          ),
                                        );
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              data["message"] ??
                                                  "Signup successful",
                                            ),
                                          ),
                                        );
                                      } else {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              data["message"] ??
                                                  "Something went wrong",
                                            ),
                                          ),
                                        );
                                      }
                                    } catch (e) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(content: Text("Error: $e")),
                                      );
                                    }
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green.shade300,
                                  elevation: 6,
                                  padding: EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                ),
                                child: Text(
                                  "Sign Up",
                                  style: TextStyle(
                                    fontSize: width * 0.042,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: height * 0.04),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "Already have an account? ",
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: width * 0.04,
                                  ),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: Text(
                                    "Log-in",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: width * 0.045,
                                    ),
                                  ),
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
