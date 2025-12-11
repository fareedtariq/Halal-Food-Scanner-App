import 'package:get/get.dart';

// --- Views ---
import 'package:halal_scanner/features/splash/view/splash_view.dart';
import '../features/home/views/account_view.dart';
import '../features/home/views/home_views.dart';
import '../features/authentication/views/login_view.dart';
import '../features/authentication/views/otp_view.dart';
import '../features/authentication/views/profile_view.dart';
import '../features/onboarding/view/onboarding_view.dart';
import '../features/welcome/view/welcome_view.dart';


class AppRoutes {
  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const welcome = '/welcome';
  static const login = '/login';
  static const otp = '/otp';
  static const profile = '/profile'; // This is likely the "Edit Profile" or "Create Profile"
  static const account = '/account'; // New Route for "My Account" Tab
  static const home = '/home';

  static List<GetPage> routes = [
    GetPage(name: splash, page: () => const SplashView()),
    GetPage(name: onboarding, page: () => const OnboardingView()),
    GetPage(name: welcome, page: () => const WelcomeView()),
    GetPage(name: login, page: () => const LoginView()),
    GetPage(name: otp, page: () => const OtpView()),
    GetPage(name: profile, page: () => const ProfileScreen()),
    GetPage(name: home, page: () => HomeScreen()),
    GetPage(name: account, page: () => const AccountScreen()),
  ];
}