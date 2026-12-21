import 'package:flutter/material.dart';

import '../../../wallets/data/wallet_model.dart';
import '../../data/transaction_model.dart';
import 'quick_add_category_panel.dart';
import 'quick_add_numpad_panel.dart';
import 'quick_add_wallet_panel.dart';

/// Active bottom input panel inside the Quick Add sheet.
enum QuickAddPanel { numpad, category, wallet, destinationWallet }

/// Fixed-height animated switcher for the Quick Add bottom input panel.
class QuickAddPanelSwitcher extends StatelessWidget {
  const QuickAddPanelSwitcher({
    super.key,
    required this.activePanel,
    required this.wallets,
    required this.categories,
    required this.selectedWallet,
    required this.selectedToWallet,
    required this.selectedCategory,
    required this.onDigit,
    required this.onTripleZero,
    required this.onBackspace,
    required this.onClearAmount,
    required this.onSelectCategory,
    required this.onSelectWallet,
    required this.onSelectToWallet,
  });

  static const double panelHeight = 236;

  final QuickAddPanel activePanel;
  final List<WalletModel> wallets;
  final List<CategoryModel> categories;
  final WalletModel? selectedWallet;
  final WalletModel? selectedToWallet;
  final CategoryModel? selectedCategory;
  final ValueChanged<String> onDigit;
  final VoidCallback onTripleZero;
  final VoidCallback onBackspace;
  final VoidCallback onClearAmount;
  final ValueChanged<CategoryModel> onSelectCategory;
  final ValueChanged<WalletModel> onSelectWallet;
  final ValueChanged<WalletModel> onSelectToWallet;

  @override
  Widget build(BuildContext context) {
    final child = switch (activePanel) {
      QuickAddPanel.numpad => QuickAddNumpadPanel(
        key: const ValueKey(QuickAddPanel.numpad),
        onDigit: onDigit,
        onTripleZero: onTripleZero,
        onBackspace: onBackspace,
        onClear: onClearAmount,
      ),
      QuickAddPanel.category => QuickAddCategoryPanel(
        key: const ValueKey(QuickAddPanel.category),
        categories: categories,
        selectedCategory: selectedCategory,
        onSelected: onSelectCategory,
      ),
      QuickAddPanel.wallet => QuickAddWalletPanel(
        key: const ValueKey(QuickAddPanel.wallet),
        wallets: wallets,
        selectedWallet: selectedWallet,
        onSelected: onSelectWallet,
      ),
      QuickAddPanel.destinationWallet => QuickAddWalletPanel(
        key: const ValueKey(QuickAddPanel.destinationWallet),
        wallets: wallets,
        selectedWallet: selectedToWallet,
        onSelected: onSelectToWallet,
      ),
    };

    return SizedBox(
      height: panelHeight,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        child: child,
      ),
    );
  }
}
