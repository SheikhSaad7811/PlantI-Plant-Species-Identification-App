import 'package:flutter/material.dart';

import 'ui/onboarding_screen.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Onboarding Screen',
      home: Scaffold(body: OnboardingScreen()),
      debugShowCheckedModeBanner: false,
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:leafspec/ui/onboarding_screen.dart';

// class ThemeController extends GetxController {
//   var isDarkMode = false.obs;

//   void toggleTheme() {
//     isDarkMode.value = !isDarkMode.value;
//     Get.changeThemeMode(isDarkMode.value ? ThemeMode.dark : ThemeMode.light);
//   }
// }

// class MyApp extends StatelessWidget {
//   final ThemeController themeController = Get.put(ThemeController());

//   @override
//   Widget build(BuildContext context) {
//     return Obx(() => GetMaterialApp(
//           debugShowCheckedModeBanner: false,
//           // theme: ThemeData.light(),
//           // darkTheme: ThemeData.dark(),
//           // themeMode: themeController.isDarkMode.value ? ThemeMode.dark : ThemeMode.light,
//           title: 'Onboarding Screen',
//           home: Scaffold(body: OnboardingScreen()),
//         ));
//   }
// }
