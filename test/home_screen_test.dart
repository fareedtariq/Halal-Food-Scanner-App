import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:halal_scanner/features/home/views/home_views.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    Get.reset();
  });
  tearDown(Get.reset);

  testWidgets('Home renders its header, scan action, and recent state', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(GetMaterialApp(home: HomeScreen()));
    await tester.pumpAndSettle();

    expect(find.text('HalalScans'), findsOneWidget);
    expect(
      find.textContaining('Check it before', findRichText: true),
      findsOneWidget,
    );
    expect(find.text('Recent scans'), findsOneWidget);
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('Scan'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home fits a narrow screen with larger text', (tester) async {
    tester.view.physicalSize = const Size(960, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      GetMaterialApp(
        home: const HomeScreen(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(1.8)),
          child: child!,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('HalalScans'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
