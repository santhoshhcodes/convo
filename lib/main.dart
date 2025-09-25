import 'dart:convert';

import 'package:chatapp/bottom.dart';
import 'package:chatapp/provider/color.dart';
import 'package:chatapp/setting.dart';
import 'package:chatapp/login%20screen/signup.dart';
import 'package:chatapp/provider/themeProvider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:responsive_framework/responsive_wrapper.dart';
import 'package:responsive_framework/utils/scroll_behavior.dart';
import 'Controller/postController.dart';
import 'editprofile.dart';
import 'firebase_options.dart';

import 'home.dart';
import 'login screen/login.dart';
import 'package:shared_preferences/shared_preferences.dart';


Future<void> main() async {

    Get.put(PostController());

  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );


  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: const MyApp(),
    ),
  );

}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  Future<String?> _getUserId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString("_id");
  }

  Future<bool> _doesProfileExist(String userId) async {
    try {
      final response = await http.get(
          Uri.parse("http://localhost:3000/convo/profile?userId=$userId"));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data != null && (data is Map || (data is List && data.isNotEmpty));
      }
    } catch (err) {
      throw Exception(err);
    }
    return false;
  }

  Future<Widget> _determineStartPage() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    String? userId = prefs.getString("_id");


    if (userId == null) {
      return const Login();
    }

    else{
      return const bottomNav();
    }

  }


  @override
  Widget build(BuildContext context) {
    final themepro = Provider.of<ThemeProvider>(context);

    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      builder: (context, widget) => ResponsiveWrapper.builder(
        ClampingScrollWrapper.builder(context, widget!),
        maxWidth: 1200,
        minWidth: 450,
        defaultScale: true,
        breakpoints: const [
          ResponsiveBreakpoint.resize(450, name: MOBILE),
          ResponsiveBreakpoint.autoScale(800, name: TABLET),
          ResponsiveBreakpoint.resize(1000, name: DESKTOP),
          ResponsiveBreakpoint.autoScale(2460, name: "4K"),
        ],
        background: Container(color: const Color(0xFFF5F5F5)),
      ),
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: themepro.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: FutureBuilder<Widget>(
        future: _determineStartPage(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.hasData) {
            return snapshot.data!;
          }
          return const Login();
        },
      ),
    );
  }
}