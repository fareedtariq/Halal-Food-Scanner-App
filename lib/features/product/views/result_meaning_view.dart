import 'package:flutter/material.dart';
import '../../../widgets/halal_lens_ui.dart';

class ResultMeaningScreen extends StatelessWidget {
  const ResultMeaningScreen({super.key});

  static const _meanings = <(String, String, String)>[
    (
      'labelled_halal',
      'Labelled halal',
      'The available product information includes a halal label or claim. HalalScans does not independently certify products.',
    ),
    (
      'haram',
      'Haram',
      'The available product information indicates a concern under the app’s current classification rules. Review the listed ingredients and seek qualified guidance if unsure.',
    ),
    (
      'doubtful',
      'Doubtful',
      'The available information is uncertain or incomplete. Check the product packaging and consult a trusted certifier.',
    ),
    (
      'not_verified',
      'Not verified',
      'There is not enough reliable product information to provide a result. This does not mean the product is halal or haram.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HalalLensColors.background,
      appBar: AppBar(title: const Text('Understanding results')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: HalalLensColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: HalalLensColors.border),
            ),
            child: const Text(
              'Results are based on product information currently available from Open Food Facts. They are informational and are not a religious ruling or independent certification.',
              style: TextStyle(
                color: HalalLensColors.textSecondary,
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 16),
          for (final (status, label, explanation) in _meanings) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: HalalLensColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: HalalLensColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HalalStatusBadge(status: status, label: label),
                  const SizedBox(height: 10),
                  Text(
                    explanation,
                    style: const TextStyle(
                      color: HalalLensColors.textPrimary,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
