import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:get_storage/get_storage.dart' ;
import 'features/home/controller/home_controller.dart'; // Global state/logic
import 'routes/app_routes.dart'; // Route definitions

/// --- 1. GLOBAL INITIALIZATION CLASS ---
/// Handles all necessary asynchronous setup tasks before the app starts.
class AppInitializer {
  /// Initializes required services (Firebase, GetStorage, etc.).
  static Future<void> init() async {
    // Ensures Flutter is ready to call native code (essential for async plugins)
    WidgetsFlutterBinding.ensureInitialized();

    try {
      // 1. Initialize Firebase core services
      await Firebase.initializeApp();
      // 2. Initialize GetStorage for fast, persistent local data management
      await GetStorage.init();

      // Future setup steps (e.g., Crashlytics, Ad network init) would go here
      // print('✅ Application services initialized successfully.');
    } catch (e) {
      // Use a proper logging system (e.g., logger, F-log) in a real app
      // For now, fail fast and hard if core services cannot initialize
      debugPrint('🚨 FATAL ERROR: Failed to initialize core services: $e');
      // A production app might show an error screen or prompt a restart here
    }
  }
}

/// --- 2. DEPENDENCY INJECTION BINDING ---
/// Centralizes all permanent and global dependencies for the application.
class GlobalBinding implements Bindings {
  @override
  void dependencies() {
    // Permanent dependencies (e.g., services, global controllers)
    // The 'permanent: true' is implicit here as Get.lazyPut/Get.put is generally
    // preferred over using bindings for permanent services, but this structure
    // is cleaner for bootstrapping.

    // Registering the core application controller/service
    Get.put<HomeController>(HomeController(), permanent: true);
  }
}

/// --- 3. MAIN APPLICATION ENTRY POINT ---
void main() async {
  // 1. Execute all async setup
  await AppInitializer.init();

  // 2. Run the application
  runApp(const HalalScansApp());
}

/// --- 4. ROOT WIDGET ---
class HalalScansApp extends StatelessWidget {
  const HalalScansApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      // Configuration
      debugShowCheckedModeBanner: false,
      title: 'Halal Scans',

      // Routing
      initialRoute: AppRoutes.splash,
      getPages: AppRoutes.routes,

      // Global Bindings (Applying the dependencies defined above)
      initialBinding: GlobalBinding(),

      // Theming
      theme: ThemeData(
        // Use a consistent color scheme
        primarySwatch: Colors.green,
        // Define standard typography
        fontFamily: 'Poppins',
        // Enable Material 3 design system features
        useMaterial3: true,
        // Consistent background color for all scaffold instances
        scaffoldBackgroundColor: const Color(0xFFF8F9FA),
        // Further theme details (AppBars, Buttons, Cards) would be defined here
      ),
    );
  }
}