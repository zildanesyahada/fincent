import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../data/dashboard_snapshot.dart';

/// Single row inside [RecentTransactionsCard].
class RecentTransactionRow extends StatelessWidget {
  const RecentTransactionRow({
    super.key,
    required this.item,
    required this.isMasked,
  });

  final RecentTransactionItem item;
  final bool isMasked;

  @override
  Widget build(BuildContext context) {
    final isIncome = item.type == 'income';
    final isTransfer = item.type == 'transfer';
    final accent = isIncome
        ? AppColors.successText
        : isTransfer
        ? AppColors.info
        : AppColors.errorText;
    final softBg = isIncome
        ? AppColors.successSoft
        : isTransfer
        ? AppColors.infoSoft
        : AppColors.errorSoft;
    final icon = isIncome
        ? Icons.download_rounded
        : isTransfer
        ? Icons.swap_horiz_rounded
        : Icons.shopping_cart_outlined;
    final signedValue = isIncome ? item.amount : -item.amount.abs();
    final amountText = isMasked
        ? 'Rp ••••••'
        : isTransfer
        ? CurrencyFormatter.formatIdr(item.amount)
        : CurrencyFormatter.formatIdr(signedValue, showSign: isIncome);
    final meta = [
      item.categoryName,
      item.walletName,
      if (item.timeLabel.isNotEmpty) item.timeLabel,
    ].join(' • ');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: softBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 18, color: accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  meta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            amountText,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: accent,
              fontFeatures: AppTextStyles.tabularFigures,
            ),
          ),
        ],
      ),
    );
  }
}
