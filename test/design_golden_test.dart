import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:halal_scanner/features/authentication/controller/auth_flow_policy.dart';
import 'package:halal_scanner/features/authentication/controller/profile_controller.dart';
import 'package:halal_scanner/features/authentication/models/user_model.dart';
import 'package:halal_scanner/features/authentication/views/login_view.dart';
import 'package:halal_scanner/features/authentication/views/otp_view.dart';
import 'package:halal_scanner/features/authentication/views/profile_view.dart';
import 'package:halal_scanner/features/home/controller/history_controller.dart';
import 'package:halal_scanner/features/home/controller/home_controller.dart';
import 'package:halal_scanner/features/home/controller/search_controller.dart'
    as search;
import 'package:halal_scanner/features/home/views/account_view.dart';
import 'package:halal_scanner/features/home/views/history_view.dart';
import 'package:halal_scanner/features/home/views/home_views.dart';
import 'package:halal_scanner/features/home/views/results_meaning_view.dart';
import 'package:halal_scanner/features/home/views/search_view.dart';
import 'package:halal_scanner/features/home/views/support_views.dart';
import 'package:halal_scanner/features/onboarding/controller/onboarding_controller.dart';
import 'package:halal_scanner/features/onboarding/view/onboarding_view.dart';
import 'package:halal_scanner/features/product/controller/favorites_controller.dart';
import 'package:halal_scanner/features/product/controller/product_controller.dart';
import 'package:halal_scanner/features/product/views/favorites_view.dart';
import 'package:halal_scanner/features/product/views/products_view.dart';
import 'package:halal_scanner/features/scanner/controller/scanner_controller.dart';
import 'package:halal_scanner/features/scanner/views/scanner_view.dart';
import 'package:halal_scanner/features/splash/controller/splash_controller.dart';
import 'package:halal_scanner/features/splash/view/splash_view.dart';
import 'package:halal_scanner/utils/constants/design_tokens.dart';
import 'package:halal_scanner/utils/theme/theme.dart';
import 'package:openfoodfacts/openfoodfacts.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final fonts = FontLoader(DesignTokens.fontFamily)
      ..addFont(rootBundle.load('assets/fonts/PlusJakartaSans-400.ttf'))
      ..addFont(rootBundle.load('assets/fonts/PlusJakartaSans-500.ttf'))
      ..addFont(rootBundle.load('assets/fonts/PlusJakartaSans-600.ttf'))
      ..addFont(rootBundle.load('assets/fonts/PlusJakartaSans-700.ttf'))
      ..addFont(rootBundle.load('assets/fonts/PlusJakartaSans-800.ttf'));
    await fonts.load();
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    Get.testMode = true;
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('splash', (tester) async {
    final controller = SplashController()
      ..logoOpacity.value = 1
      ..titleOpacity.value = 1
      ..subtitleOpacity.value = 1
      ..titleOffset.value = 0;
    await _expectGolden(tester, 'splash', SplashView(controller: controller));
  });

  for (var page = 0; page < 3; page++) {
    testWidgets('onboarding page ${page + 1}', (tester) async {
      final controller = OnboardingController();
      await _pumpScreen(tester, OnboardingView(controller: controller));
      if (page > 0) {
        controller.pageController.jumpToPage(page);
        controller.onPageChanged(page);
        await tester.pumpAndSettle();
      }
      await _matchGolden(tester, 'onboarding_${page + 1}');
      controller.onClose();
    });
  }

  testWidgets('guest Home', (tester) async {
    await _expectGolden(
      tester,
      'home',
      HomeScreen(controller: HomeController()),
    );
  });

  testWidgets('barcode scanner', (tester) async {
    final controller = ScannerController(autoInitialize: false);
    await _expectGolden(
      tester,
      'scan_barcode',
      ScannerScreen(
        controller: controller,
        cameraPreview: const ColoredBox(color: DesignTokens.scannerBackground),
      ),
    );
    controller.onClose();
  });

  testWidgets('search results', (tester) async {
    final controller = search.SearchController(loadPopularProducts: false);
    controller.onInit();
    controller
      ..searchQuery.value = 'Sample'
      ..currentSearchText.value = 'Sample'
      ..textCtrl.text = 'Sample'
      ..productList.assignAll([
        _sampleProduct('A', labels: 'en:halal'),
        _sampleProduct('B', ingredients: 'milk, whey, flour'),
        _sampleProduct('C', ingredients: 'pork gelatin'),
        _sampleProduct('D'),
      ]);
    await _expectGolden(tester, 'search', SearchScreen(controller: controller));
    controller.onClose();
  });

  testWidgets('local history', (tester) async {
    final controller = HistoryController()
      ..isLoading.value = false
      ..groupedHistory.value = {
        'Today': [
          _historyItem('A', 'Labelled halal'),
          _historyItem('B', 'Doubtful'),
          _historyItem('C', 'Haram'),
          _historyItem('D', 'Not verified'),
        ],
      };
    await _expectGolden(
      tester,
      'history',
      HistoryScreen(controller: controller),
    );
  });

  testWidgets('product details', (tester) async {
    await _expectGolden(
      tester,
      'product',
      ProductDetailScreen(
        barcode: '0000000000001',
        controller: _productController(),
      ),
    );
  });

  testWidgets('saved product details', (tester) async {
    final controller = _productController()..isFavorite.value = true;
    await _expectGolden(
      tester,
      'product_saved',
      ProductDetailScreen(barcode: '0000000000001', controller: controller),
    );
  });

  testWidgets('favorites', (tester) async {
    final controller = FavoritesController()
      ..products.assignAll([_sampleProductData('A', labels: 'en:halal')]);
    await _expectGolden(
      tester,
      'favorites',
      FavoritesScreen(isAuthenticated: true, controller: controller),
    );
  });

  testWidgets('guest profile', (tester) async {
    await _expectGolden(tester, 'profile_guest', _accountContent());
  });

  testWidgets('profile sign in', (tester) async {
    await _expectGolden(tester, 'profile_sign_in', _phoneEntry('Sign in'));
  });

  testWidgets('profile OTP', (tester) async {
    await _expectGolden(tester, 'profile_otp', _otpEntry());
  });

  testWidgets('profile setup', (tester) async {
    final controller = ProfileController();
    await _expectGolden(
      tester,
      'profile_setup_from_profile',
      ProfileSetupContent(controller: controller),
    );
    controller.onClose();
  });

  testWidgets('signed-in profile', (tester) async {
    await _expectGolden(
      tester,
      'profile_signed_in',
      _accountContent(
        user: UserModel(
          firstName: 'Amina',
          lastName: 'Khan',
          email: '',
          phone: '+92 300 123 4567',
          country: 'Pakistan',
          city: 'Lahore',
        ),
      ),
    );
  });

  testWidgets('favorite sign in', (tester) async {
    await _expectGolden(
      tester,
      'favorite_sign_in',
      _phoneEntry('Sign in to save this product'),
    );
  });

  testWidgets('favorite OTP', (tester) async {
    await _expectGolden(tester, 'favorite_otp', _otpEntry());
  });

  testWidgets('favorite profile setup', (tester) async {
    final controller = ProfileController();
    await _expectGolden(
      tester,
      'favorite_profile_setup',
      ProfileSetupContent(
        controller: controller,
        authRequest: const AuthFlowRequest(action: ProtectedAction.favorite),
      ),
    );
    controller.onClose();
  });

  testWidgets('result meanings', (tester) async {
    await _expectGolden(
      tester,
      'result_meanings',
      const ResultsMeaningsScreen(),
    );
  });

  testWidgets('help and feedback', (tester) async {
    await _expectGolden(tester, 'help', const HelpAndFeedbackScreen());
  });

  testWidgets('privacy', (tester) async {
    await _expectGolden(tester, 'privacy', const PrivacyScreen());
  });
}

Future<void> _expectGolden(
  WidgetTester tester,
  String name,
  Widget screen,
) async {
  await _pumpScreen(tester, screen);
  await _matchGolden(tester, name);
}

Future<void> _pumpScreen(WidgetTester tester, Widget screen) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  await tester.pumpWidget(
    GetMaterialApp(
      debugShowCheckedModeBanner: false,
      theme: FAppTheme.lightTheme,
      home: MediaQuery(
        data: const MediaQueryData(
          size: Size(390, 844),
          devicePixelRatio: 1,
          padding: EdgeInsets.only(top: 24),
          viewPadding: EdgeInsets.only(top: 24),
        ),
        child: screen,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _matchGolden(WidgetTester tester, String name) async {
  await expectLater(
    find.byType(Scaffold).first,
    matchesGoldenFile('goldens/design/$name.png'),
  );
  tester.view.resetPhysicalSize();
  tester.view.resetDevicePixelRatio();
}

PhoneEntryContent _phoneEntry(String title) {
  final controller = TextEditingController(text: '3001234567');
  return PhoneEntryContent(
    title: title,
    phoneController: controller,
    isLoading: false,
    onPhoneChanged: (_) {},
    onSend: () {},
  );
}

OtpEntryContent _otpEntry() => OtpEntryContent(
  phone: '+92 ••• ••• 4567',
  otpController: TextEditingController(),
  otpFocusNode: FocusNode(),
  isLoading: false,
  canResend: false,
  resendSeconds: 30,
  onChanged: (_) {},
  onVerify: () {},
  onResend: () {},
);

Widget _accountContent({UserModel? user}) => Scaffold(
  backgroundColor: DesignTokens.background,
  body: SafeArea(
    child: AccountContent(
      user: user,
      isLoggingOut: false,
      onContinue: () {},
      onFavorites: () {},
      onMeanings: () {},
      onHelp: () {},
      onPrivacy: () {},
      onLogout: () {},
    ),
  ),
);

ProductController _productController() => ProductController()
  ..isLoading.value = false
  ..productData.value = _sampleProductData('A', labels: 'en:halal')
  ..isFavorite.value = false;

Product _sampleProduct(String suffix, {String? labels, String? ingredients}) {
  final data =
      _sampleProductData(suffix, labels: labels, ingredients: ingredients)
        ..['brands'] = 'Sample result'
        ..remove('quantity');
  return Product.fromJson(data);
}

Map<String, dynamic> _sampleProductData(
  String suffix, {
  String? labels,
  String? ingredients,
}) => {
  'barcode': '000000000000$suffix',
  'product_name': 'Sample product $suffix',
  'brands': suffix == 'A' ? 'Sample scan' : 'Sample result',
  'quantity': '100 g',
  'labels': labels ?? '',
  'ingredients_text': ingredients ?? '[Ingredient list from product data]',
};

HistoryItem _historyItem(String suffix, String status) => HistoryItem(
  barcode: '000000000000$suffix',
  productName: 'Sample product $suffix',
  brand: 'Sample scan',
  imageUrl: '',
  nutriScore: '',
  scanDate: DateTime(2026, 1, 1),
  status: status,
);
