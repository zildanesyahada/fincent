import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/idr_input_formatter.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../data/analytics_models.dart';
import '../providers/analytics_provider.dart';
import 'add_goal_sheet.dart';

/// Goals sub-tab powered by the existing SQLite `goals` table.
class AnalyticsGoalsTab extends StatelessWidget {
  const AnalyticsGoalsTab({
    super.key,
    required this.provider,
    this.isMasked = false,
  });

  final AnalyticsProvider provider;
  final bool isMasked;

  Future<void> _showDepositDialog(BuildContext context, GoalModel goal) async {
    final ctrl = TextEditingController();
    final added = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Add Funds to ${goal.name}'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, ThousandsSeparatorInputFormatter()],
          decoration: const InputDecoration(prefixText: 'Rp ', hintText: '0'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ThousandsSeparatorInputFormatter.parseToInt(ctrl.text)),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (added != null && added > 0 && goal.id != null) {
      await provider.depositGoal(goal.id!, added);
    }
  }

  @override
  Widget build(BuildContext context) {
    final goals = provider.goals;
    if (goals.isEmpty) {
      return EmptyStateView(
        icon: Icons.savings_outlined,
        title: 'No savings goals yet',
        message: 'Create a goal to stay motivated and track your progress.',
        actionLabel: '+ Create Goal',
        onAction: () => showAddGoalSheet(context, provider: provider),
      );
    }

    return Column(
      children: [
        for (var i = 0; i < goals.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 36, height: 36,
                      decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(10)),
                      child: const Icon(Icons.savings_outlined, size: 18, color: AppColors.primary),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(goals[i].name, maxLines: 1, overflow: TextOverflow.ellipsis, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700)),
                    ),
                    Text('${goals[i].percent}%', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary, fontFeatures: AppTextStyles.tabularFigures)),
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert_rounded, size: 18, color: AppColors.textSecondary),
                      onSelected: (v) {
                        if (v == 'edit') {
                          showAddGoalSheet(context, provider: provider, editing: goals[i]);
                        } else if (goals[i].id != null) {
                          provider.deleteGoal(goals[i].id!);
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'edit', child: Text('Edit Goal')),
                        PopupMenuItem(value: 'delete', child: Text('Delete Goal')),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(value: goals[i].progress, minHeight: 6, backgroundColor: AppColors.surfaceSubtle, valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary)),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        isMasked ? 'Rp •••• / Rp ••••' : '${CurrencyFormatter.formatIdr(goals[i].currentAmount)} / ${CurrencyFormatter.formatIdr(goals[i].targetAmount)}',
                        maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(fontSize: 11.5, color: AppColors.textSecondary, fontFeatures: AppTextStyles.tabularFigures),
                      ),
                    ),
                    TextButton(onPressed: () => _showDepositDialog(context, goals[i]), child: const Text('+ Save')),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
