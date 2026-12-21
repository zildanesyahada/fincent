import 'package:flutter/material.dart';

import '../../../../core/widgets/empty_state_view.dart';

/// Placeholder screen for the on-demand AI Financial Advisor chat room.
class AiAdvisorScreen extends StatelessWidget {
  const AiAdvisorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Fincent AI')),
      body: const EmptyStateView(
        icon: Icons.auto_awesome_outlined,
        title: 'AI Advisor',
        message: 'Ask personalized questions based on your offline financial summary.',
      ),
    );
  }
}
