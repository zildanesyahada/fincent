import 'package:flutter/material.dart';

import '../../../../core/widgets/empty_state_view.dart';

/// Placeholder screen for Settings (categories, demo data, CSV export, reset).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: const EmptyStateView(
        icon: Icons.settings_outlined,
        title: 'Settings',
        message: 'Manage custom categories, load demo data, export CSV, or reset data.',
      ),
    );
  }
}
