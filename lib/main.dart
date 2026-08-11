import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'bindings/initial_binding.dart';
import 'routes/app_pages.dart';

void main()async {
  WidgetsFlutterBinding.ensureInitialized(); // ណែនាំឱ្យថែមជួរនេះ ដើម្បីកុំឱ្យមានបញ្ហា Lifecycle ជាមួយ GetX
 
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Doctor Booking App',
      debugShowCheckedModeBanner: false,
      initialBinding: InitialBinding(),
      initialRoute: AppPages.INITIAL,
      getPages: AppPages.routes,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue), // ទម្រង់ Material 3 ថ្មី
        useMaterial3: true,
      ),
    );
  }
}