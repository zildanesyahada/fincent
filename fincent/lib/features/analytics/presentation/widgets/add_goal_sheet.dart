import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/idr_input_formatter.dart';
import '../../data/analytics_models.dart';
import '../providers/analytics_provider.dart';

/// Opens a clean modal bottom sheet to create or edit a savings goal.
Future<void> showAddGoalSheet(
  BuildContext context, {
  required AnalyticsProvider provider,
  GoalModel? editing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppConstants.radiusSheetTop)),
    ),
    builder: (_) => _AddGoalSheet(provider: provider, editing: editing),
  );
}

class _AddGoalSheet extends StatefulWidget {
  const _AddGoalSheet({required this.provider, this.editing});
  final AnalyticsProvider provider;
  final GoalModel? editing;

  @override
  State<_AddGoalSheet> createState() => _AddGoalSheetState();
}

class _AddGoalSheetState extends State<_AddGoalSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _targetCtrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.editing?.name ?? '');
    _targetCtrl = TextEditingController(
      text: widget.editing == null
          ? ''
          : ThousandsSeparatorInputFormatter.formatDigits(widget.editing!.targetAmount),
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _targetCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    final target = ThousandsSeparatorInputFormatter.parseToInt(_targetCtrl.text);
    if (_saving || name.isEmpty || target <= 0) return;
    setState(() => _saving = true);
    final old = widget.editing;
    await widget.provider.saveGoal(
      GoalModel(
        id: old?.id,
        name: name,
        targetAmount: target,
        currentAmount: old?.currentAmount ?? 0,
        createdAt: old?.createdAt ?? DateTime.now().toIso8601String(),
      ),
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final amountStyle = GoogleFonts.poppins(
      fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary, fontFeatures: AppTextStyles.tabularFigures,
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(99)))),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(widget.editing == null ? 'Create Goal' : 'Edit Goal', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700)),
              IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded)),
            ],
          ),
          const SizedBox(height: 12),
          Text('Goal Name', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
          const SizedBox(height: 6),
          TextField(
            controller: _nameCtrl,
            style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
            decoration: InputDecoration(
              filled: true, fillColor: AppColors.background, hintText: 'e.g. Emergency Fund',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
            ),
          ),
          const SizedBox(height: 14),
          Text('Target Amount', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
          const SizedBox(height: 6),
          TextField(
            controller: _targetCtrl,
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
          SizedBox(
            width: double.infinity, height: 50,
            child: FilledButton(
              onPressed: _save,
              style: FilledButton.styleFrom(backgroundColor: AppColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
              child: Text('Save Goal', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }
}
