import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_icon_mapper.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_dropdown_menu.dart';
import '../../../wallets/data/wallet_model.dart';
import '../../data/transaction_model.dart';
import 'picker_pill_button.dart';

/// Anchored inline dropdown pickers for Wallet, Category, and Transfer.
class QuickAddPickersRow extends StatelessWidget {
  const QuickAddPickersRow({
    super.key,
    required this.type,
    required this.wallets,
    required this.categories,
    required this.selectedWallet,
    required this.selectedToWallet,
    required this.selectedCategory,
    required this.onSelectWallet,
    required this.onSelectToWallet,
    required this.onSwapWallets,
    required this.onSelectCategory,
  });

  final String type;
  final List<WalletModel> wallets;
  final List<CategoryModel> categories;
  final WalletModel? selectedWallet;
  final WalletModel? selectedToWallet;
  final CategoryModel? selectedCategory;
  final ValueChanged<WalletModel> onSelectWallet;
  final ValueChanged<WalletModel> onSelectToWallet;
  final VoidCallback onSwapWallets;
  final ValueChanged<CategoryModel> onSelectCategory;

  List<AppDropdownOption<WalletModel>> _walletOptions() => [
    for (final w in wallets)
      AppDropdownOption<WalletModel>(
        value: w,
        label: w.name,
        subtitle: w.type,
        trailingText: CurrencyFormatter.formatIdr(w.balance),
        icon: AppIconMapper.walletIcon(w.iconName),
        iconColor: AppIconMapper.parseColor(w.colorHex),
      ),
  ];

  List<AppDropdownOption<CategoryModel>> _categoryOptions() => [
    for (final c in categories)
      AppDropdownOption<CategoryModel>(
        value: c,
        label: c.name,
        icon: AppIconMapper.categoryIcon(c.iconName),
        iconColor: AppIconMapper.parseColor(c.colorHex),
      ),
  ];

  @override
  Widget build(BuildContext context) {
    final walletOpts = _walletOptions();
    if (type == 'transfer') {
      return Row(
        children: [
          Expanded(
            child: AppDropdownMenu<WalletModel>(
              options: walletOpts,
              selectedValue: selectedWallet,
              onSelected: onSelectWallet,
              menuWidth: 270,
              child: PickerPillButton(
                icon: AppIconMapper.walletIcon(selectedWallet?.iconName),
                label: selectedWallet?.name ?? 'From Wallet',
                color: AppColors.textPrimary,
                background: AppColors.surface,
                borderColor: AppColors.border,
              ),
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: onSwapWallets,
            borderRadius: BorderRadius.circular(999),
            child: Container(
              width: 34, height: 34,
              decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle),
              child: const Icon(Icons.swap_horiz_rounded, size: 18, color: AppColors.primary),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: AppDropdownMenu<WalletModel>(
              options: walletOpts,
              selectedValue: selectedToWallet,
              onSelected: onSelectToWallet,
              menuWidth: 270,
              child: PickerPillButton(
                icon: AppIconMapper.walletIcon(selectedToWallet?.iconName),
                label: selectedToWallet?.name ?? 'To Wallet',
                color: AppColors.primary,
                background: AppColors.primarySoft,
                borderColor: const Color(0xFFC7D2FE),
              ),
            ),
          ),
        ],
      );
    }

    final isIncome = type == 'income';
    return Row(
      children: [
        Expanded(
          child: AppDropdownMenu<WalletModel>(
            options: walletOpts,
            selectedValue: selectedWallet,
            onSelected: onSelectWallet,
            menuWidth: 270,
            child: PickerPillButton(
              icon: AppIconMapper.walletIcon(selectedWallet?.iconName),
              label: selectedWallet?.name ?? 'Select Wallet',
              color: AppColors.textPrimary,
              background: AppColors.surface,
              borderColor: AppColors.border,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: AppDropdownMenu<CategoryModel>(
            options: _categoryOptions(),
            selectedValue: selectedCategory,
            onSelected: onSelectCategory,
            menuWidth: 230,
            child: PickerPillButton(
              icon: AppIconMapper.categoryIcon(selectedCategory?.iconName),
              label: selectedCategory?.name ?? 'Category',
              color: isIncome ? AppColors.successText : AppColors.errorText,
              background: isIncome ? AppColors.successSoft : AppColors.errorSoft,
              borderColor: isIncome ? const Color(0xFFA7F3D0) : const Color(0xFFFECDD3),
            ),
          ),
        ),
      ],
    );
  }
}
