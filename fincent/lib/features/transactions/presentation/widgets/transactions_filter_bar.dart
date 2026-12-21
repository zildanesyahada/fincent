import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_icon_mapper.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_dropdown_menu.dart';
import '../providers/transaction_provider.dart';
import 'filter_chip_button.dart';

/// Search bar + anchored dropdown filter chips matching FigCraft `1486`/`888`.
class TransactionsFilterBar extends StatelessWidget {
  const TransactionsFilterBar({super.key, required this.provider});

  final TransactionProvider provider;

  @override
  Widget build(BuildContext context) {
    final activeWallet = provider.wallets.where((w) => w.id == provider.walletIdFilter).firstOrNull;
    final activeCategory = provider.categories.where((c) => c.id == provider.categoryIdFilter).firstOrNull;
    final typeLabel = provider.typeFilter == null
        ? 'Type'
        : '${provider.typeFilter![0].toUpperCase()}${provider.typeFilter!.substring(1)}';
    final now = provider.selectedMonth;
    final monthOptions = [
      for (var i = -5; i <= 2; i++)
        AppDropdownOption<DateTime>(
          value: DateTime(now.year, now.month + i),
          label: DateFormatter.formatMonthYear(DateTime(now.year, now.month + i)),
          icon: Icons.calendar_today_outlined,
          iconColor: AppColors.primary,
        ),
    ];

    return Column(
      children: [
        TextField(
          onChanged: provider.setSearchQuery,
          style: GoogleFonts.poppins(fontSize: 13),
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.surface,
            prefixIcon: const Icon(Icons.search_rounded, size: 19, color: AppColors.textSecondary),
            hintText: 'Search transactions...',
            hintStyle: GoogleFonts.poppins(fontSize: 13, color: AppColors.textTertiary),
            contentPadding: const EdgeInsets.symmetric(vertical: 10),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.border)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.primary)),
          ),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              AppDropdownMenu<DateTime>(
                options: monthOptions,
                selectedValue: DateTime(now.year, now.month),
                onSelected: provider.setMonth,
                menuWidth: 200,
                child: FilterChipButton(label: DateFormatter.formatMonthYear(now), highlighted: true),
              ),
              const SizedBox(width: 8),
              AppDropdownMenu<String>(
                options: const [
                  AppDropdownOption(value: 'all', label: 'All Types', icon: Icons.list_alt_rounded, iconColor: AppColors.textSecondary),
                  AppDropdownOption(value: 'expense', label: 'Expense', icon: Icons.arrow_upward_rounded, iconColor: AppColors.errorText),
                  AppDropdownOption(value: 'income', label: 'Income', icon: Icons.arrow_downward_rounded, iconColor: AppColors.successText),
                  AppDropdownOption(value: 'transfer', label: 'Transfer', icon: Icons.swap_horiz_rounded, iconColor: AppColors.primary),
                ],
                selectedValue: provider.typeFilter ?? 'all',
                onSelected: (v) => provider.setTypeFilter(v == 'all' ? null : v),
                menuWidth: 200,
                child: FilterChipButton(label: typeLabel, highlighted: provider.typeFilter != null),
              ),
              const SizedBox(width: 8),
              AppDropdownMenu<int>(
                options: [
                  const AppDropdownOption(value: -1, label: 'All Wallets', icon: Icons.account_balance_wallet_outlined, iconColor: AppColors.textSecondary),
                  for (final w in provider.wallets)
                    AppDropdownOption(
                      value: w.id ?? -1,
                      label: w.name,
                      subtitle: w.type,
                      trailingText: CurrencyFormatter.formatIdr(w.balance),
                      icon: AppIconMapper.walletIcon(w.iconName),
                      iconColor: AppIconMapper.parseColor(w.colorHex),
                    ),
                ],
                selectedValue: provider.walletIdFilter ?? -1,
                onSelected: (id) => provider.setWalletFilter(id == -1 ? null : id),
                menuWidth: 265,
                child: FilterChipButton(label: activeWallet?.name ?? 'Wallet', highlighted: provider.walletIdFilter != null),
              ),
              const SizedBox(width: 8),
              AppDropdownMenu<int>(
                options: [
                  const AppDropdownOption(value: -1, label: 'All Categories', icon: Icons.grid_view_rounded, iconColor: AppColors.textSecondary),
                  for (final c in provider.categories)
                    AppDropdownOption(
                      value: c.id,
                      label: c.name,
                      icon: AppIconMapper.categoryIcon(c.iconName),
                      iconColor: AppIconMapper.parseColor(c.colorHex),
                    ),
                ],
                selectedValue: provider.categoryIdFilter ?? -1,
                onSelected: (id) => provider.setCategoryFilter(id == -1 ? null : id),
                menuWidth: 225,
                child: FilterChipButton(label: activeCategory?.name ?? 'Category', highlighted: provider.categoryIdFilter != null),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
