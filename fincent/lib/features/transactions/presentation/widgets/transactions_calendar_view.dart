import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/transaction_list_tile.dart';
import '../../data/transaction_model.dart';

/// 7-column monthly calendar with daily net totals matching FigCraft `888`.
class TransactionsCalendarView extends StatelessWidget {
  const TransactionsCalendarView({
    super.key,
    required this.selectedMonth,
    required this.selectedDay,
    required this.transactions,
    required this.onChangeMonth,
    required this.onSelectDay,
    required this.onTapTransaction,
  });

  final DateTime selectedMonth;
  final DateTime selectedDay;
  final List<TransactionModel> transactions;
  final ValueChanged<int> onChangeMonth;
  final ValueChanged<DateTime> onSelectDay;
  final ValueChanged<TransactionModel> onTapTransaction;

  @override
  Widget build(BuildContext context) {
    final first = DateTime(selectedMonth.year, selectedMonth.month, 1);
    final daysInMonth = DateTime(selectedMonth.year, selectedMonth.month + 1, 0).day;
    final leadingBlanks = first.weekday - 1;
    final dailyNet = <int, int>{};
    for (final tx in transactions) {
      final d = tx.parsedDate;
      if (d.year == selectedMonth.year && d.month == selectedMonth.month) {
        final delta = tx.type == 'income' ? tx.amount : (tx.type == 'expense' ? -tx.amount : 0);
        dailyNet[d.day] = (dailyNet[d.day] ?? 0) + delta;
      }
    }
    final selIso = DateFormatter.formatIsoDate(selectedDay);
    final dayItems = transactions.where((t) => t.date == selIso).toList();
    final dayNet = dayItems.fold<int>(0, (s, t) => t.type == 'income' ? s + t.amount : (t.type == 'expense' ? s - t.amount : s));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(onPressed: () => onChangeMonth(-1), icon: const Icon(Icons.chevron_left_rounded)),
                  Text(DateFormat('MMMM yyyy', 'en_US').format(selectedMonth), style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700)),
                  IconButton(onPressed: () => onChangeMonth(1), icon: const Icon(Icons.chevron_right_rounded)),
                ],
              ),
              Row(
                children: [
                  for (final w in const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'])
                    Expanded(child: Center(child: Text(w, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)))),
                ],
              ),
              const SizedBox(height: 8),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: leadingBlanks + daysInMonth,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, childAspectRatio: 0.9),
                itemBuilder: (_, index) {
                  if (index < leadingBlanks) return const SizedBox.shrink();
                  final day = index - leadingBlanks + 1;
                  final date = DateTime(selectedMonth.year, selectedMonth.month, day);
                  final isSelected = selectedDay.year == date.year && selectedDay.month == date.month && selectedDay.day == day;
                  final net = dailyNet[day] ?? 0;
                  return InkWell(
                    onTap: () => onSelectDay(date),
                    borderRadius: BorderRadius.circular(12),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: isSelected ? AppColors.primary : Colors.transparent, shape: BoxShape.circle),
                          child: Text('$day', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: isSelected ? Colors.white : AppColors.textPrimary)),
                        ),
                        if (net != 0)
                          Text(
                            '${net > 0 ? '+' : '-'}${CurrencyFormatter.formatCompactIdr(net.abs()).replaceFirst('Rp ', '')}',
                            style: GoogleFonts.poppins(fontSize: 9, fontWeight: FontWeight.w600, color: net > 0 ? AppColors.successText : AppColors.errorText, fontFeatures: AppTextStyles.tabularFigures),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(DateFormat('EEE, MMM d', 'en_US').format(selectedDay), style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700)),
            if (dayNet != 0)
              Text(CurrencyFormatter.formatIdr(dayNet, showSign: dayNet > 0), style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: dayNet > 0 ? AppColors.successText : AppColors.errorText, fontFeatures: AppTextStyles.tabularFigures)),
          ],
        ),
        const SizedBox(height: 8),
        if (dayItems.isEmpty)
          Text('No transactions on this date.', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary))
        else
          for (final item in dayItems)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Container(
                decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
                child: TransactionListTile(title: item.displayTitle, subtitle: item.displaySubtitle, type: item.type, amount: item.amount, onTap: () => onTapTransaction(item)),
              ),
            ),
      ],
    );
  }
}
