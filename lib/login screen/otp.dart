import 'dart:async';
import 'package:chatapp/home.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class OTP extends StatefulWidget {
  final String verificationId;

  const OTP({super.key, required this.verificationId});

  @override
  State<OTP> createState() => _OTPState();
}

class _OTPState extends State<OTP> {
  TextEditingController otpController = TextEditingController();
  bool isLoading = false;

  // Countdown timer
  int secondsRemaining = 60;
  bool enableResend = false;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    startTimer();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void startTimer() {
    setState(() {
      secondsRemaining = 60;
      enableResend = false;
    });

    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (secondsRemaining == 0) {
        setState(() => enableResend = true);
        timer.cancel();
      } else {
        setState(() => secondsRemaining--);
      }
    });
  }

  void verifyOTP() async {
    String otp = otpController.text.trim();

    if (otp.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter a valid 6-digit OTP")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: widget.verificationId,
        smsCode: otp,
      );

      await FirebaseAuth.instance.signInWithCredential(credential);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Login Successful")),
      );

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => ChatHomePage()),
            (route) => false,
      );
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Invalid OTP: ${e.message}")),
      );
    }

    setState(() => isLoading = false);
  }

  void resendOTP() async {
    // Call Firebase again to resend OTP
    await FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: FirebaseAuth.instance.currentUser?.phoneNumber ?? '',
      timeout: const Duration(seconds: 60),
      verificationCompleted: (credential) async {},
      verificationFailed: (e) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("❌ ${e.message}")));
      },
      codeSent: (verificationId, resendToken) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text("OTP resent")));
        startTimer();
      },
      codeAutoRetrievalTimeout: (verificationId) {},
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Enter OTP")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: otpController,
              maxLength: 6,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                counterText: "",
                hintText: "Enter 6-digit OTP",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton(
              onPressed: verifyOTP,
              child: const Text("Verify"),
            ),
            const SizedBox(height: 20),
            TextButton(
              onPressed: enableResend ? resendOTP : null,
              child: Text(
                enableResend
                    ? "Resend OTP"
                    : "Resend OTP in $secondsRemaining sec",
                style: TextStyle(
                    color: enableResend ? Colors.blue : Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
