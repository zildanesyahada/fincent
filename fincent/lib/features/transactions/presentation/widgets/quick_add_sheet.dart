import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/idr_input_formatter.dart';
import '../../../wallets/data/wallet_model.dart';
import '../../data/transaction_model.dart';
import '../providers/transaction_provider.dart';
import 'quick_add_amount_field.dart';
import 'quick_add_note_date_row.dart';
import 'quick_add_pickers_row.dart';
import 'quick_add_type_switcher.dart';

/// Opens the Quick Add modal bottom sheet for creating or editing a transaction.
Future<void> showQuickAddSheet(
  BuildContext context, {
  required TransactionProvider provider,
  TransactionModel? initialTransaction,
}) async {
  await provider.loadAll();
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context, isScrollControlled: true, backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppConstants.radiusSheetTop))),
    builder: (_) => _QuickAddSheet(provider: provider, initialTransaction: initialTransaction),
  );
}

class _QuickAddSheet extends StatefulWidget {
  const _QuickAddSheet({required this.provider, this.initialTransaction});
  final TransactionProvider provider;
  final TransactionModel? initialTransaction;

  @override
  State<_QuickAddSheet> createState() => _QuickAddSheetState();
}

class _QuickAddSheetState extends State<_QuickAddSheet> {
  late String _type;
  late DateTime _selectedDate;
  late final TextEditingController _amountCtrl;
  late final TextEditingController _noteCtrl;
  WalletModel? _wallet;
  WalletModel? _toWallet;
  CategoryModel? _category;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final tx = widget.initialTransaction;
    final wallets = widget.provider.wallets;
    _type = tx?.type ?? 'expense';
    _selectedDate = tx?.parsedDate ?? DateTime.now();
    _amountCtrl = TextEditingController(
      text: tx == null ? '' : ThousandsSeparatorInputFormatter.formatDigits(tx.amount),
    );
    _noteCtrl = TextEditingController(text: tx?.note ?? '');
    if (wallets.isNotEmpty) {
      _wallet = wallets.firstWhere((w) => w.id == tx?.walletId, orElse: () => wallets.first);
      _toWallet = wallets.firstWhere((w) => w.id == tx?.toWalletId,
          orElse: () => wallets.length > 1 ? wallets[1] : wallets.first);
    }
    _syncCategory(tx?.categoryId);
  }

  void _syncCategory([int? preferredId]) {
    if (_type == 'transfer') { _category = null; return; }
    final list = widget.provider.categoriesForType(_type);
    _category = list.isEmpty ? null : list.firstWhere((c) => c.id == preferredId, orElse: () => list.first);
  }

  Future<void> _save() async {
    final amount = ThousandsSeparatorInputFormatter.parseToInt(_amountCtrl.text);
    if (_saving || amount <= 0 || _wallet?.id == null) return;
    if (_type == 'transfer' && (_toWallet?.id == null || _toWallet!.id == _wallet!.id)) return;
    setState(() => _saving = true);
    final old = widget.initialTransaction;
    final tx = TransactionModel(
      id: old?.id, type: _type, amount: amount, walletId: _wallet!.id!,
      toWalletId: _type == 'transfer' ? _toWallet!.id : null,
      categoryId: _type == 'transfer' ? null : _category?.id,
      note: _noteCtrl.text.trim(), date: DateFormatter.formatIsoDate(_selectedDate),
      createdAt: old?.createdAt ?? DateTime.now().toIso8601String(),
    );
    if (old == null) { await widget.provider.addTransaction(tx); } else { await widget.provider.updateTransaction(old, tx); }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, bottom + 20),
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(99))),
          const SizedBox(height: 12),
          Row(children: [
            IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded, size: 22)),
            Expanded(child: Center(child: QuickAddTypeSwitcher(selectedType: _type, onChanged: (t) => setState(() { _type = t; _syncCategory(); })))),
            const SizedBox(width: 40),
          ]),
          const SizedBox(height: 16),
          QuickAddAmountField(controller: _amountCtrl, type: _type),
          const SizedBox(height: 18),
          QuickAddPickersRow(
            type: _type,
            wallets: widget.provider.wallets,
            categories: widget.provider.categoriesForType(_type),
            selectedWallet: _wallet,
            selectedToWallet: _toWallet,
            selectedCategory: _category,
            onSelectWallet: (w) => setState(() => _wallet = w),
            onSelectToWallet: (w) => setState(() => _toWallet = w),
            onSwapWallets: () => setState(() { final tmp = _wallet; _wallet = _toWallet; _toWallet = tmp; }),
            onSelectCategory: (c) => setState(() => _category = c),
          ),
          const SizedBox(height: 12),
          QuickAddNoteDateRow(
            noteController: _noteCtrl, type: _type, selectedDate: _selectedDate,
            onPickDate: () async {
              final d = await showDatePicker(context: context, initialDate: _selectedDate, firstDate: DateTime(2020), lastDate: DateTime(2035));
              if (d != null) setState(() => _selectedDate = d);
            },
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity, height: 50,
            child: FilledButton(
              onPressed: _save,
              style: FilledButton.styleFrom(backgroundColor: AppColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
              child: Text('Save', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600)),
            ),
          ),
        ]),
      ),
    );
  }
}
