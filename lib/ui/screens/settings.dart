// import 'package:flutter/material.dart';
// import 'package:get/get.dart';

// class ThemeController extends GetxController {
//   var isDarkMode = false.obs;

//   void toggleTheme() {
//     isDarkMode.value = !isDarkMode.value;
//     Get.changeThemeMode(isDarkMode.value ? ThemeMode.dark : ThemeMode.light);
//   }
// }

// class SettingsPage extends StatelessWidget {
//   final ThemeController themeController = Get.put(ThemeController());

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Settings', style: TextStyle(fontWeight: FontWeight.bold)),
//         backgroundColor: themeController.isDarkMode.value ? Colors.green[900] : Colors.green,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             ListTile(
//               leading: Icon(Icons.brightness_6, color: Colors.green),
//               title: Text('Dark Mode', style: TextStyle(fontSize: 18)),
//               trailing: Obx(() => Switch(
//                     value: themeController.isDarkMode.value,
//                     onChanged: (value) {
//                       themeController.toggleTheme();
//                     },
//                   )),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }