import 'package:flutter/material.dart';

import '../../../../core/widgets/empty_state_view.dart';

/// Placeholder screen for managing wallets and inter-wallet transfers.
class WalletsScreen extends StatelessWidget {
  const WalletsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Wallets')),
      body: const EmptyStateView(
        icon: Icons.account_balance_wallet_outlined,
        title: 'Wallets',
        message: 'Create, edit, and transfer between your wallets here.',
      ),
    );
  }
}
