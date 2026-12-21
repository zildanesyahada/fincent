import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/app_icon_mapper.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../wallets/data/wallet_model.dart';

/// In-place scrollable wallet/bank selector replacing the numpad.
class QuickAddWalletPanel extends StatelessWidget {
  const QuickAddWalletPanel({
    super.key,
    required this.wallets,
    required this.selectedWallet,
    required this.onSelected,
  });

  final List<WalletModel> wallets;
  final WalletModel? selectedWallet;
  final ValueChanged<WalletModel> onSelected;

  @override
  Widget build(BuildContext context) {
    if (wallets.isEmpty) {
      return Center(
        child: Text(
          'No wallets available',
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 4),
      itemCount: wallets.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final wallet = wallets[index];
        final isSelected = wallet.id == selectedWallet?.id;
        return _WalletListTile(
          wallet: wallet,
          selected: isSelected,
          onTap: () => onSelected(wallet),
        );
      },
    );
  }
}

class _WalletListTile extends StatelessWidget {
  const _WalletListTile({
    required this.wallet,
    required this.selected,
    required this.onTap,
  });

  final WalletModel wallet;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = AppIconMapper.parseColor(wallet.colorHex);
    return Material(
      color: selected ? AppColors.primarySoft : AppColors.background,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  AppIconMapper.walletIcon(wallet.iconName),
                  size: 18,
                  color: accent,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      wallet.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                        color: selected ? AppColors.primary : AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      wallet.type,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                CurrencyFormatter.formatIdr(wallet.balance),
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                  fontFeatures: AppTextStyles.tabularFigures,
                ),
              ),
              if (selected) ...[
                const SizedBox(width: 6),
                const Icon(
                  Icons.check_circle_rounded,
                  size: 18,
                  color: AppColors.primary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
