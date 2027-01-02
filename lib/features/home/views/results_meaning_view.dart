import 'package:flutter/material.dart';
import '../../../utils/constants/design_tokens.dart';
import '../../../widgets/design/design_widgets.dart';

class ResultsMeaningsScreen extends StatelessWidget {
  const ResultsMeaningsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: DesignTokens.background,
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
        children: [
          const DesignPageHeader(title: 'What results mean'),
          const SizedBox(height: 12),
          const SizedBox(
            height: 76,
            child: _MeaningCard(
              title: 'Haram',
              description: 'A haram ingredient was found.',
            ),
          ),
          const SizedBox(height: 12),
          const SizedBox(
            height: 76,
            child: _MeaningCard(
              title: 'Doubtful',
              description: 'The source is unclear or data is missing.',
            ),
          ),
          const SizedBox(height: 12),
          const SizedBox(
            height: 98,
            child: _MeaningCard(
              title: 'Labelled halal',
              description:
                  'The product data shows a halal label. We have not checked it.',
            ),
          ),
          const SizedBox(height: 12),
          const SizedBox(
            height: 76,
            child: _MeaningCard(
              title: 'Not verified',
              description: 'We cannot confirm it either way.',
            ),
          ),
        ],
      ),
    ),
  );
}

class _MeaningCard extends StatelessWidget {
  const _MeaningCard({required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) => DesignCard(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: DesignTokens.text,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          description,
          style: const TextStyle(
            fontSize: 14,
            height: 1.35,
            color: DesignTokens.mutedText,
          ),
        ),
      ],
    ),
  );
}
