import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:get_storage/get_storage.dart';
import 'features/home/controller/home_controller.dart'; // Global state/logic
import 'routes/app_routes.dart'; // Route definitions

/// --- 1. GLOBAL INITIALIZATION CLASS ---
/// Handles all necessary asynchronous setup tasks before the app starts.
class AppInitializer {
  /// Initializes required services (Firebase, GetStorage, etc.).
  static Future<String?> init() async {
    // Ensures Flutter is ready to call native code (essential for async plugins)
    WidgetsFlutterBinding.ensureInitialized();

    try {
      // 1. Initialize Firebase core services
      if (Firebase.apps.isEmpty) await Firebase.initializeApp();
      // 2. Initialize GetStorage for fast, persistent local data management
      await GetStorage.init();

      // Future setup steps (e.g., Crashlytics, Ad network init) would go here
      // print('✅ Application services initialized successfully.');
      return null;
    } catch (e) {
      debugPrint('HalalScans service initialization failed: $e');
      return 'HalalScans could not initialize required services. Check your connection and retry.';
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
  final startupError = await AppInitializer.init();
  runApp(AppBootstrap(startupError: startupError));
}

class AppBootstrap extends StatefulWidget {
  const AppBootstrap({super.key, required this.startupError});

  final String? startupError;

  @override
  State<AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends State<AppBootstrap> {
  late String? _startupError = widget.startupError;
  bool _isRetrying = false;

  Future<void> _retryInitialization() async {
    setState(() => _isRetrying = true);
    final error = await AppInitializer.init();
    if (!mounted) return;
    setState(() {
      _startupError = error;
      _isRetrying = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_startupError == null) return const HalalScansApp();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'HalalScans',
      theme: ThemeData(
        primarySwatch: Colors.green,
        fontFamily: 'Poppins',
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8F9FA),
      ),
      home: StartupFailureScreen(
        message: _startupError!,
        isRetrying: _isRetrying,
        onRetry: _retryInitialization,
      ),
    );
  }
}

class StartupFailureScreen extends StatelessWidget {
  const StartupFailureScreen({
    super.key,
    required this.message,
    required this.isRetrying,
    required this.onRetry,
  });

  final String message;
  final bool isRetrying;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 56,
                  color: Color(0xFF2E8B57),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Unable to start HalalScans',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Text(message, textAlign: TextAlign.center),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: isRetrying ? null : onRetry,
                  child: isRetrying
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// --- 4. ROOT WIDGET ---
class HalalScansApp extends StatelessWidget {
  const HalalScansApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      // Configuration
      debugShowCheckedModeBanner: false,
      title: 'HalalScans',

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
