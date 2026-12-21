import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../wallets/data/wallet_model.dart';
import '../../data/transaction_model.dart';
import '../providers/transaction_provider.dart';
import 'quick_add_amount_field.dart';
import 'quick_add_header_row.dart';
import 'quick_add_note_date_row.dart';
import 'quick_add_panel_switcher.dart';
import 'quick_add_pickers_row.dart';

/// Opens the Quick Add modal bottom sheet for creating or editing a transaction.
Future<void> showQuickAddSheet(BuildContext context, {required TransactionProvider provider, TransactionModel? initialTransaction}) async {
  await provider.loadAll();
  if (!context.mounted) return;
  await showModalBottomSheet<void>(context: context, isScrollControlled: true, backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppConstants.radiusSheetTop))),
    builder: (_) => _QuickAddSheet(provider: provider, initialTransaction: initialTransaction));
}

class _QuickAddSheet extends StatefulWidget {
  const _QuickAddSheet({required this.provider, this.initialTransaction});
  final TransactionProvider provider;
  final TransactionModel? initialTransaction;

  @override
  State<_QuickAddSheet> createState() => _QuickAddSheetState();
}

class _QuickAddSheetState extends State<_QuickAddSheet> {
  static const int _maxDigits = 12;
  late String _type, _amountDigits;
  late DateTime _selectedDate;
  late final _noteCtrl = TextEditingController(text: widget.initialTransaction?.note ?? '');
  late final _noteFocusNode = FocusNode()..addListener(_onNoteFocusChanged);
  QuickAddPanel _activePanel = QuickAddPanel.numpad;
  WalletModel? _wallet, _toWallet;
  CategoryModel? _category;
  bool _saving = false, _noteFocused = false;
  double _lastViewInsetsBottom = 0;

  int get _amount => int.tryParse(_amountDigits) ?? 0;

  @override
  void initState() {
    super.initState();
    final tx = widget.initialTransaction;
    final wallets = widget.provider.wallets;
    _type = tx?.type ?? 'expense';
    _selectedDate = tx?.parsedDate ?? DateTime.now();
    _amountDigits = tx != null && tx.amount > 0 ? tx.amount.toString() : '';
    if (wallets.isNotEmpty) {
      _wallet = wallets.firstWhere((w) => w.id == tx?.walletId, orElse: () => wallets.first);
      _toWallet = wallets.firstWhere((w) => w.id == tx?.toWalletId, orElse: () => wallets.length > 1 ? wallets[1] : wallets.first);
    }
    _syncCategory(tx?.categoryId);
  }

  void _onNoteFocusChanged() {
    if (_noteFocused != _noteFocusNode.hasFocus) setState(() => _noteFocused = _noteFocusNode.hasFocus);
  }

  void _syncCategory([int? preferredId]) {
    if (_type == 'transfer') { _category = null; return; }
    final list = widget.provider.categoriesForType(_type);
    _category = list.isEmpty ? null : list.firstWhere((c) => c.id == preferredId, orElse: () => list.first);
  }

  void _switchPanel(QuickAddPanel target) {
    final wasEditingNote = _noteFocusNode.hasFocus;
    FocusScope.of(context).unfocus();
    setState(() => _activePanel = !wasEditingNote && _activePanel == target && target != QuickAddPanel.numpad ? QuickAddPanel.numpad : target);
  }

  void _appendDigits(String chunk) {
    final next = _amountDigits.isEmpty && chunk.startsWith('0') ? '' : '$_amountDigits$chunk';
    if (next.length <= _maxDigits) setState(() => _amountDigits = next);
  }

  Future<void> _save() async {
    if (_saving || _amount <= 0 || _wallet?.id == null) return;
    if (_type == 'transfer' && (_toWallet?.id == null || _toWallet!.id == _wallet!.id)) return;
    setState(() => _saving = true);
    final old = widget.initialTransaction;
    final tx = TransactionModel(id: old?.id, type: _type, amount: _amount, walletId: _wallet!.id!,
      toWalletId: _type == 'transfer' ? _toWallet!.id : null, categoryId: _type == 'transfer' ? null : _category?.id,
      note: _noteCtrl.text.trim(), date: DateFormatter.formatIsoDate(_selectedDate), createdAt: old?.createdAt ?? DateTime.now().toIso8601String());
    if (old == null) { await widget.provider.addTransaction(tx); } else { await widget.provider.updateTransaction(old, tx); }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _pickDate() async {
    _noteFocusNode.unfocus();
    final d = await showDatePicker(context: context, initialDate: _selectedDate, firstDate: DateTime(2020), lastDate: DateTime(2035));
    if (d != null) setState(() => _selectedDate = d);
  }

  void _onTypeChanged(String t) => setState(() {
    _type = t; _syncCategory();
    if (_type == 'transfer' && _activePanel == QuickAddPanel.category) _activePanel = QuickAddPanel.numpad;
    if (_type != 'transfer' && _activePanel == QuickAddPanel.destinationWallet) _activePanel = QuickAddPanel.numpad;
  });

  @override
  void dispose() { _noteFocusNode..removeListener(_onNoteFocusChanged)..dispose(); _noteCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    if (_lastViewInsetsBottom > 0 && bottom == 0 && _noteFocusNode.hasFocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) { if (mounted) _noteFocusNode.unfocus(); });
    }
    _lastViewInsetsBottom = bottom;
    final hidePanel = _noteFocused || bottom > 0;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, bottom + 16),
      child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(99))),
        const SizedBox(height: 10),
        QuickAddHeaderRow(selectedType: _type, onClose: () => Navigator.pop(context), onTypeChanged: _onTypeChanged),
        const SizedBox(height: 10),
        QuickAddAmountField(amount: _amount, type: _type, isActive: !hidePanel && _activePanel == QuickAddPanel.numpad, onTap: () => _switchPanel(QuickAddPanel.numpad)),
        const SizedBox(height: 12),
        QuickAddPickersRow(type: _type, activePanel: hidePanel ? QuickAddPanel.numpad : _activePanel, selectedWallet: _wallet, selectedToWallet: _toWallet, selectedCategory: _category,
          onTapWallet: () => _switchPanel(QuickAddPanel.wallet), onTapToWallet: () => _switchPanel(QuickAddPanel.destinationWallet),
          onSwapWallets: () => setState(() { final tmp = _wallet; _wallet = _toWallet; _toWallet = tmp; }), onTapCategory: () => _switchPanel(QuickAddPanel.category)),
        const SizedBox(height: 10),
        QuickAddNoteDateRow(noteController: _noteCtrl, noteFocusNode: _noteFocusNode, type: _type, selectedDate: _selectedDate,
          onNoteSubmitted: () => _noteFocusNode.unfocus(), onPickDate: _pickDate),
        if (!hidePanel) Padding(padding: const EdgeInsets.only(top: 12), child: QuickAddPanelSwitcher(
          activePanel: _activePanel, wallets: widget.provider.wallets, categories: widget.provider.categoriesForType(_type),
          selectedWallet: _wallet, selectedToWallet: _toWallet, selectedCategory: _category, onDigit: _appendDigits, onTripleZero: () => _appendDigits('000'),
          onBackspace: () { if (_amountDigits.isNotEmpty) setState(() => _amountDigits = _amountDigits.substring(0, _amountDigits.length - 1)); },
          onClearAmount: () => setState(() => _amountDigits = ''),
          onSelectCategory: (c) => setState(() { _category = c; _activePanel = QuickAddPanel.numpad; }),
          onSelectWallet: (w) => setState(() { _wallet = w; _activePanel = QuickAddPanel.numpad; }),
          onSelectToWallet: (w) => setState(() { _toWallet = w; _activePanel = QuickAddPanel.numpad; }),
        )),
        const SizedBox(height: 12),
        SizedBox(width: double.infinity, height: 48, child: FilledButton(onPressed: _save,
          style: FilledButton.styleFrom(backgroundColor: AppColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
          child: Text('Save', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600)))),
      ])),
    );
  }
}
