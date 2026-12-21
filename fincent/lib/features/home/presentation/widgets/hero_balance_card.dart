import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import 'hero_flow_metric.dart';

/// Dark navy-to-indigo balance hero card matching FigCraft `702`.
class HeroBalanceCard extends StatelessWidget {
  const HeroBalanceCard({
    super.key,
    required this.totalBalance,
    required this.monthlyIncome,
    required this.monthlyExpense,
    required this.isMasked,
    required this.onToggleMask,
  });

  final int totalBalance;
  final int monthlyIncome;
  final int monthlyExpense;
  final bool isMasked;
  final VoidCallback onToggleMask;

  @override
  Widget build(BuildContext context) {
    final balanceText = isMasked
        ? 'Rp ••••••••'
        : CurrencyFormatter.formatIdr(totalBalance);
    final incomeText = isMasked
        ? 'Rp ••••••'
        : CurrencyFormatter.formatIdr(monthlyIncome, showSign: true);
    final expenseText = isMasked
        ? 'Rp ••••••'
        : CurrencyFormatter.formatIdr(-monthlyExpense.abs());

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0F172A), Color(0xFF1E1B4B), Color(0xFF3730A3)],
          stops: [0.0, 0.55, 1.0],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x381E293B),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Balance',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFFCBD5E1),
                ),
              ),
              InkWell(
                onTap: onToggleMask,
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(
                    isMasked
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 18,
                    color: const Color(0xFFCBD5E1),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            balanceText,
            style: GoogleFonts.poppins(
              fontSize: 28,
              height: 1.15,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
              color: AppColors.primaryContent,
              fontFeatures: AppTextStyles.tabularFigures,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: HeroFlowMetric(
                  label: 'Income',
                  amount: incomeText,
                  icon: Icons.arrow_downward_rounded,
                  accent: const Color(0xFF10B981),
                ),
              ),
              Container(width: 1, height: 32, color: const Color(0x33FFFFFF)),
              const SizedBox(width: 16),
              Expanded(
                child: HeroFlowMetric(
                  label: 'Expense',
                  amount: expenseText,
                  icon: Icons.arrow_upward_rounded,
                  accent: const Color(0xFFF43F5E),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
