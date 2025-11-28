import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:get_storage/get_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'features/home/controller/home_controller.dart';
import 'routes/app_routes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp();

  // Initialize GetStorage
  await GetStorage.init();

  // Test SharedPreferences
  await _testSharedPreferences();

  // Global HomeController
  Get.put(HomeController(), permanent: true);

  runApp(const HalalScansApp());
}

/// Test SharedPreferences functionality
Future<void> _testSharedPreferences() async {
  try {
    print('=== TESTING SHARED PREFERENCES ===');
    final prefs = await SharedPreferences.getInstance();

    // Test write
    await prefs.setString('test_key', 'test_value');
    print('✅ Test write successful');

    // Test read
    final value = prefs.getString('test_key');
    print('✅ Test read: $value');

    // Check for existing data
    final hasRecentlyScanned = prefs.containsKey('recently_scanned');
    print('Has recently_scanned data: $hasRecentlyScanned');

    if (hasRecentlyScanned) {
      final data = prefs.getString('recently_scanned');
      print('Recently scanned data exists (${data?.length} characters)');
    }

    print('=== SHARED PREFERENCES TEST COMPLETE ===');
  } catch (e) {
    print('❌ SharedPreferences test failed: $e');
  }
}

class HalalScansApp extends StatelessWidget {
  const HalalScansApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Halal Scans',
      initialRoute: AppRoutes.splash,
      getPages: AppRoutes.routes,

      theme: ThemeData(
        primarySwatch: Colors.green,
        fontFamily: 'Poppins',
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8F9FA),
      ),
    );
  }
}
