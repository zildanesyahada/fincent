import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_icon_mapper.dart';
import '../../../wallets/data/wallet_model.dart';
import '../../data/transaction_model.dart';
import 'picker_pill_button.dart';
import 'quick_add_panel_switcher.dart';

/// Picker chips row that switches the in-place bottom panel.
class QuickAddPickersRow extends StatelessWidget {
  const QuickAddPickersRow({
    super.key,
    required this.type,
    required this.activePanel,
    required this.selectedWallet,
    required this.selectedToWallet,
    required this.selectedCategory,
    required this.onTapWallet,
    required this.onTapToWallet,
    required this.onSwapWallets,
    required this.onTapCategory,
  });

  final String type;
  final QuickAddPanel activePanel;
  final WalletModel? selectedWallet;
  final WalletModel? selectedToWallet;
  final CategoryModel? selectedCategory;
  final VoidCallback onTapWallet;
  final VoidCallback onTapToWallet;
  final VoidCallback onSwapWallets;
  final VoidCallback onTapCategory;

  @override
  Widget build(BuildContext context) {
    if (type == 'transfer') {
      return Row(
        children: [
          Expanded(
            child: PickerPillButton(
              icon: AppIconMapper.walletIcon(selectedWallet?.iconName),
              label: selectedWallet?.name ?? 'From Wallet',
              color: AppColors.textPrimary,
              background: AppColors.surface,
              borderColor: AppColors.border,
              isActive: activePanel == QuickAddPanel.wallet,
              onTap: onTapWallet,
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: onSwapWallets,
            borderRadius: BorderRadius.circular(999),
            child: Container(
              width: 34,
              height: 34,
              decoration: const BoxDecoration(
                color: AppColors.primarySoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.swap_horiz_rounded,
                size: 18,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: PickerPillButton(
              icon: AppIconMapper.walletIcon(selectedToWallet?.iconName),
              label: selectedToWallet?.name ?? 'To Wallet',
              color: AppColors.primary,
              background: AppColors.primarySoft,
              borderColor: const Color(0xFFC7D2FE),
              isActive: activePanel == QuickAddPanel.destinationWallet,
              onTap: onTapToWallet,
            ),
          ),
        ],
      );
    }

    final isIncome = type == 'income';
    return Row(
      children: [
        Expanded(
          child: PickerPillButton(
            icon: AppIconMapper.walletIcon(selectedWallet?.iconName),
            label: selectedWallet?.name ?? 'Select Wallet',
            color: AppColors.textPrimary,
            background: AppColors.surface,
            borderColor: AppColors.border,
            isActive: activePanel == QuickAddPanel.wallet,
            onTap: onTapWallet,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: PickerPillButton(
            icon: AppIconMapper.categoryIcon(selectedCategory?.iconName),
            label: selectedCategory?.name ?? 'Category',
            color: isIncome ? AppColors.successText : AppColors.errorText,
            background: isIncome ? AppColors.successSoft : AppColors.errorSoft,
            borderColor: isIncome
                ? const Color(0xFFA7F3D0)
                : const Color(0xFFFECDD3),
            isActive: activePanel == QuickAddPanel.category,
            onTap: onTapCategory,
          ),
        ),
      ],
    );
  }
}
