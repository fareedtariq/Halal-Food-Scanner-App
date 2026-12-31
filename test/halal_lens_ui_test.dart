import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:halal_scanner/widgets/halal_lens_ui.dart';

void main() {
  testWidgets('status badges distinguish known and unknown classifications', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              HalalStatusBadge(status: 'halal'),
              HalalStatusBadge(status: 'haram'),
              HalalStatusBadge(status: 'mushbooh'),
              HalalStatusBadge(status: 'unknown'),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Halal'), findsOneWidget);
    expect(find.text('Haram'), findsOneWidget);
    expect(find.text('Mushbooh'), findsOneWidget);
    expect(find.text('Unknown'), findsOneWidget);
  });

  testWidgets('unknown verification explains the source and uncertainty', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: VerificationStatusCard(
            status: 'unknown',
            detail:
                'There is not enough product information to determine a halal status.',
          ),
        ),
      ),
    );

    expect(find.text('Unknown / Not verified'), findsOneWidget);
    expect(
      find.text(
        'There is not enough product information to determine a halal status.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Open Food Facts'), findsOneWidget);
    expect(
      find.textContaining('not an independent certification'),
      findsOneWidget,
    );
  });
}
