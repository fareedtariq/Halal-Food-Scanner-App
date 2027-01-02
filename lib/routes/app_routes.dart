import 'package:get/get.dart';

// --- Views ---
import 'package:halal_scanner/features/splash/view/splash_view.dart';
import '../features/home/views/account_view.dart';
import '../features/home/views/home_views.dart';
import '../features/authentication/views/login_view.dart';
import '../features/authentication/views/otp_view.dart';
import '../features/authentication/views/profile_view.dart';
import '../features/onboarding/view/onboarding_view.dart';
import '../features/product/views/favorites_view.dart';
import '../features/home/views/results_meaning_view.dart';
import '../features/home/views/support_views.dart';

class AppRoutes {
  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const otp = '/otp';
  static const profile = '/profile';
  static const account = '/account';
  static const home = '/home';
  static const favorites = '/favorites';
  static const meanings = '/results-meaning';
  static const help = '/help';
  static const privacy = '/privacy';

  static List<GetPage> routes = [
    GetPage(name: splash, page: () => const SplashView()),
    GetPage(name: onboarding, page: () => const OnboardingView()),
    GetPage(name: login, page: () => const LoginView()),
    GetPage(name: otp, page: () => const OtpView()),
    GetPage(name: profile, page: () => const ProfileScreen()),
    GetPage(name: home, page: () => HomeScreen()),
    GetPage(name: account, page: () => const AccountScreen()),
    GetPage(name: favorites, page: () => const FavoritesScreen()),
    GetPage(name: meanings, page: () => const ResultsMeaningsScreen()),
    GetPage(name: help, page: () => const HelpAndFeedbackScreen()),
    GetPage(name: privacy, page: () => const PrivacyScreen()),
  ];
}
