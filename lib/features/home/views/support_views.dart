import 'package:flutter/material.dart';
import '../../../utils/constants/design_tokens.dart';
import '../../../widgets/design/design_widgets.dart';

class HelpAndFeedbackScreen extends StatelessWidget {
  const HelpAndFeedbackScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: DesignTokens.background,
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 23, 20, 0),
        children: [
          const DesignPageHeader(title: 'Help and feedback'),
          const SizedBox(height: 18),
          const _SupportCard(
            title: 'Report a wrong result',
            detail: 'Feedback form not set up',
          ),
          const SizedBox(height: 12),
          const _SupportCard(
            title: 'Contact us',
            detail: 'Support contact not configured',
          ),
        ],
      ),
    ),
  );
}

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: DesignTokens.background,
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 23, 20, 0),
        children: const [
          DesignPageHeader(title: 'Privacy'),
          SizedBox(height: 18),
          _SupportCard(
            title: 'What the app stores',
            detail: 'Privacy policy not configured',
          ),
        ],
      ),
    ),
  );
}

class _SupportCard extends StatelessWidget {
  const _SupportCard({required this.title, required this.detail});

  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    constraints: const BoxConstraints(minHeight: 76),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: DesignTokens.card,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: DesignTokens.text,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          detail,
          style: const TextStyle(
            fontSize: 14,
            height: 1.4,
            color: DesignTokens.mutedText,
          ),
        ),
      ],
    ),
  );
}
