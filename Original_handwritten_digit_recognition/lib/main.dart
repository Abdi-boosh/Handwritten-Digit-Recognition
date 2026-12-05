import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:handwritten_digit_recognition/controller/history_controller.dart';
import 'package:handwritten_digit_recognition/controller/theme_controller.dart';
import 'package:handwritten_digit_recognition/views/auth/login_screen.dart';
import 'package:handwritten_digit_recognition/views/splash_screen.dart';


import 'controller/auth_controller.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // ✅ Activate App Check with Play Integrity
  await FirebaseAppCheck.instance.activate(
    androidProvider: AndroidProvider.playIntegrity,
  );

  // Initialize controllers with GetX
  Get.put(HistoryController());
  Get.put(ThemeController());
  Get.put(AuthController()); // Inject the AuthController

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'HDR App',
      home:SplashScreen()
    );
  }
}
