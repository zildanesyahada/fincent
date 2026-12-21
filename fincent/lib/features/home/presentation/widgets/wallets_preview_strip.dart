import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../wallets/data/wallet_model.dart';

/// Horizontal scrollable strip of wallet cards matching FigCraft `702`.
class WalletsPreviewStrip extends StatelessWidget {
  const WalletsPreviewStrip({
    super.key,
    required this.wallets,
    required this.isMasked,
  });

  final List<WalletModel> wallets;
  final bool isMasked;

  @override
  Widget build(BuildContext context) {
    if (wallets.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Text(
          'No wallets yet. Tap See All to add your first wallet.',
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      );
    }

    return SizedBox(
      height: 118,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: wallets.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (_, index) => _WalletPreviewCard(
          wallet: wallets[index],
          isMasked: isMasked,
        ),
      ),
    );
  }
}

class _WalletPreviewCard extends StatelessWidget {
  const _WalletPreviewCard({required this.wallet, required this.isMasked});

  final WalletModel wallet;
  final bool isMasked;

  Color _accentColor() {
    final clean = wallet.colorHex.replaceFirst('#', '');
    final value = int.tryParse('FF$clean', radix: 16);
    return value == null ? AppColors.primary : Color(value);
  }

  IconData _walletIcon() {
    return switch (wallet.iconName) {
      'smartphone' => Icons.smartphone_rounded,
      'layers' => Icons.layers_outlined,
      _ => Icons.shield_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    final accent = _accentColor();
    final amountText = isMasked
        ? 'Rp ••••••'
        : CurrencyFormatter.formatIdr(wallet.balance);

    return Container(
      width: 156,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(_walletIcon(), size: 17, color: accent),
              ),
              Text(
                wallet.type,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                wallet.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                amountText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  fontFeatures: AppTextStyles.tabularFigures,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
