import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:halal_scanner/features/authentication/controller/auth_flow_controller.dart';
import 'package:halal_scanner/features/authentication/controller/auth_flow_policy.dart';
import 'package:halal_scanner/features/authentication/views/phone_number_field.dart';
import 'package:halal_scanner/features/onboarding/controller/onboarding_controller.dart';
import 'package:halal_scanner/main.dart' show StartupFailureScreen;

void main() {
  group('first-launch and authentication flow', () {
    test('only shows onboarding until it has been completed', () {
      expect(AuthFlowPolicy.shouldShowOnboarding(false), isTrue);
      expect(AuthFlowPolicy.shouldShowOnboarding(true), isFalse);
    });

    test('normalizes local numbers with leading trunk zeros', () {
      expect(
        AuthFlowPolicy.normalizePhone(
          countryCode: '+92',
          localNumber: '0300 123 4567',
        ),
        '+923001234567',
      );
    });

    test('rejects phone numbers outside E.164 length limits', () {
      expect(
        AuthFlowPolicy.normalizePhone(countryCode: '+1', localNumber: '12'),
        isNull,
      );
      expect(
        AuthFlowPolicy.normalizePhone(
          countryCode: '+971',
          localNumber: '1234567890123',
        ),
        isNull,
      );
    });

    test('only asks new Firebase users to create a profile', () {
      expect(AuthFlowPolicy.shouldCreateProfile(true), isTrue);
      expect(AuthFlowPolicy.shouldCreateProfile(false), isFalse);
      expect(AuthFlowPolicy.shouldCreateProfile(null), isFalse);
    });

    test(
      'splits pasted OTP digits into six fields and ignores other input',
      () {
        expect(AuthFlowPolicy.splitOtpDigits('12a-34'), [
          '1',
          '2',
          '3',
          '4',
          '',
          '',
        ]);
        expect(AuthFlowPolicy.splitOtpDigits('123456789'), [
          '1',
          '2',
          '3',
          '4',
          '5',
          '6',
        ]);
      },
    );

    test('preserves the protected action across auth routes', () {
      const request = AuthFlowRequest(
        action: ProtectedAction.productSubmission,
      );
      final arguments = request.toArguments(phone: '+923001234567');

      expect(
        AuthFlowRequest.fromArguments(arguments)?.action,
        ProtectedAction.productSubmission,
      );
      expect(arguments['phone'], '+923001234567');
      expect(AuthFlowRequest.fromArguments(null), isNull);
    });

    test('prevents overlapping automatic and manual OTP attempts', () {
      AuthFlowController.resetAuthenticationAttempt();

      expect(AuthFlowController.beginAuthenticationAttempt(), isTrue);
      expect(AuthFlowController.beginAuthenticationAttempt(), isFalse);

      AuthFlowController.failAuthenticationAttempt();
      expect(AuthFlowController.beginAuthenticationAttempt(), isTrue);

      AuthFlowController.resetAuthenticationAttempt();
    });

    testWidgets('onboarding completion persists and opens guest Home', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(
        GetMaterialApp(
          initialRoute: '/onboarding',
          getPages: [
            GetPage(
              name: '/onboarding',
              page: () => const Scaffold(body: Text('onboarding')),
            ),
            GetPage(
              name: '/home',
              page: () => const Scaffold(body: Text('guest home')),
            ),
          ],
        ),
      );
      final controller = Get.put(OnboardingController());

      await controller.completeOnboarding();
      await tester.pumpAndSettle();

      final preferences = await SharedPreferences.getInstance();
      expect(preferences.getBool('onboarding_complete'), isTrue);
      expect(find.text('guest home'), findsOneWidget);
      Get.reset();
    });

    testWidgets(
      'phone field has a persistent label and full country selector',
      (tester) async {
        final semantics = tester.ensureSemantics();
        final phoneController = TextEditingController();
        addTearDown(phoneController.dispose);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: PhoneNumberField(
                controller: phoneController,
                onInputChanged: (_) {},
                scaleWidth: (value) => value,
                scaleHeight: (value) => value,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Phone number'), findsOneWidget);
        expect(
          find.bySemanticsLabel('Phone number with country code'),
          findsOneWidget,
        );
        final phoneInput = tester.widget<InternationalPhoneNumberInput>(
          find.byType(InternationalPhoneNumberInput),
        );
        expect(phoneInput.countries, isNull);
        expect(
          phoneInput.selectorConfig.selectorType,
          PhoneInputSelectorType.BOTTOM_SHEET,
        );
        semantics.dispose();
      },
    );

    testWidgets(
      'startup failure screen exposes retry without opening the app',
      (tester) async {
        var retried = false;
        await tester.pumpWidget(
          MaterialApp(
            home: StartupFailureScreen(
              message: 'Initialization failed.',
              isRetrying: false,
              onRetry: () => retried = true,
            ),
          ),
        );

        expect(find.text('Unable to start HalalScans'), findsOneWidget);
        expect(find.text('Initialization failed.'), findsOneWidget);
        await tester.tap(find.text('Retry'));
        expect(retried, isTrue);
      },
    );
  });
}
