import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/app_icon_mapper.dart';
import '../../../../core/utils/idr_input_formatter.dart';
import '../../data/analytics_models.dart';
import '../providers/analytics_provider.dart';

/// Opens `06.3 - Add Budget (Sheet)` for creating or editing a monthly budget.
Future<void> showAddBudgetSheet(
  BuildContext context, {
  required AnalyticsProvider provider,
  BudgetItemModel? editing,
}) {
  return showModalBottomSheet<void>(
    context: context, isScrollControlled: true, backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppConstants.radiusSheetTop))),
    builder: (_) => _AddBudgetSheet(provider: provider, editing: editing),
  );
}

class _AddBudgetSheet extends StatefulWidget {
  const _AddBudgetSheet({required this.provider, this.editing});
  final AnalyticsProvider provider;
  final BudgetItemModel? editing;

  @override
  State<_AddBudgetSheet> createState() => _AddBudgetSheetState();
}

class _AddBudgetSheetState extends State<_AddBudgetSheet> {
  late int? _categoryId;
  late final TextEditingController _limitCtrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final cats = widget.provider.expenseCategories;
    _categoryId = widget.editing?.categoryId ?? (cats.isNotEmpty ? cats.first.id : null);
    _limitCtrl = TextEditingController(
      text: widget.editing == null
          ? ''
          : ThousandsSeparatorInputFormatter.formatDigits(widget.editing!.limitAmount),
    );
  }

  @override
  void dispose() {
    _limitCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final amount = ThousandsSeparatorInputFormatter.parseToInt(_limitCtrl.text);
    if (_saving || _categoryId == null || amount <= 0) return;
    setState(() => _saving = true);
    await widget.provider.saveBudget(categoryId: _categoryId!, limitAmount: amount);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final cats = widget.provider.expenseCategories;
    final existingIds = widget.provider.budgets.map((b) => b.categoryId).toSet();
    final isEditing = widget.editing != null || (_categoryId != null && existingIds.contains(_categoryId));
    final monthLabel = DateFormat('MMMM yyyy', 'en_US').format(widget.provider.selectedMonth);
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final amountStyle = GoogleFonts.poppins(
      fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary, fontFeatures: AppTextStyles.tabularFigures,
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, bottom + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(99)))),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(isEditing ? 'Edit Budget' : 'Add Budget', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700)),
                  Text(monthLabel, style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
                ]),
                IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded)),
              ],
            ),
            const SizedBox(height: 14),
            Text('Select Category', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: cats.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, mainAxisSpacing: 8, crossAxisSpacing: 8, childAspectRatio: 0.92),
              itemBuilder: (_, i) {
                final c = cats[i];
                final selected = c.id == _categoryId;
                final accent = AppIconMapper.parseColor(c.colorHex);
                return InkWell(
                  onTap: () => setState(() => _categoryId = c.id),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.primarySoft : AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: selected ? AppColors.primary : AppColors.border),
                    ),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(AppIconMapper.categoryIcon(c.iconName), size: 20, color: accent),
                      const SizedBox(height: 4),
                      Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: GoogleFonts.poppins(fontSize: 10, fontWeight: selected ? FontWeight.w700 : FontWeight.w500)),
                    ]),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            Text('Monthly Limit', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
            const SizedBox(height: 6),
            TextField(
              controller: _limitCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, ThousandsSeparatorInputFormatter()],
              style: amountStyle,
              decoration: InputDecoration(
                filled: true, fillColor: AppColors.background, hintText: '0',
                prefixIcon: Padding(padding: const EdgeInsets.only(left: 14, right: 8), child: Text('Rp', style: amountStyle)),
                prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(width: double.infinity, height: 50, child: FilledButton(onPressed: _save, style: FilledButton.styleFrom(backgroundColor: AppColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))), child: Text('Save Budget', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600)))),
          ],
        ),
      ),
    );
  }
}
