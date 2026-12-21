import 'package:flutter/material.dart';

import '../../../../core/widgets/empty_state_view.dart';

/// Placeholder screen for Analytics (Overview, Budget, Goals).
class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Analytics')),
      body: const EmptyStateView(
        icon: Icons.pie_chart_outline_rounded,
        title: 'Analytics',
        message: 'Spending overview, monthly budgets, and savings goals will appear here.',
      ),
    );
  }
}
