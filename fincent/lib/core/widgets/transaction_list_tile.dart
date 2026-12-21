import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/currency_formatter.dart';

/// Shared transaction list row reused across Home and Transactions screens.
class TransactionListTile extends StatelessWidget {
  const TransactionListTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.type,
    required this.amount,
    this.isMasked = false,
    this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
  });

  final String title;
  final String subtitle;
  final String type;
  final int amount;
  final bool isMasked;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final isIncome = type == 'income';
    final isTransfer = type == 'transfer';
    final accent = isIncome
        ? AppColors.successText
        : isTransfer
        ? AppColors.primary
        : AppColors.errorText;
    final softBg = isIncome
        ? AppColors.successSoft
        : isTransfer
        ? AppColors.primarySoft
        : AppColors.errorSoft;
    final icon = isIncome
        ? Icons.download_rounded
        : isTransfer
        ? Icons.swap_horiz_rounded
        : Icons.shopping_cart_outlined;
    final signed = isIncome ? amount : -amount.abs();
    final amountText = isMasked
        ? 'Rp ••••••'
        : isTransfer
        ? CurrencyFormatter.formatIdr(amount)
        : CurrencyFormatter.formatIdr(signed, showSign: isIncome);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: padding,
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
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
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
      ),
    );
  }
}
