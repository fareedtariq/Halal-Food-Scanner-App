import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:halal_scanner/widgets/halal_lens_ui.dart';

void main() {
  testWidgets('status badges show cautious supported classifications', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              HalalStatusBadge(status: 'labelled_halal'),
              HalalStatusBadge(status: 'haram'),
              HalalStatusBadge(status: 'doubtful'),
              HalalStatusBadge(status: 'not_verified'),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Labelled halal'), findsOneWidget);
    expect(find.text('Haram'), findsOneWidget);
    expect(find.text('Doubtful'), findsOneWidget);
    expect(find.text('Not verified'), findsOneWidget);
    expect(find.text('Halal'), findsNothing);
  });

  testWidgets('unknown verification explains the source and uncertainty', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: VerificationStatusCard(
            status: 'not_verified',
            detail:
                'There is not enough product information to determine a halal status.',
          ),
        ),
      ),
    );

    expect(find.text('Not verified'), findsOneWidget);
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
