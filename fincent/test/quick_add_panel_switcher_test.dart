import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fincent/features/transactions/data/transaction_model.dart';
import 'package:fincent/features/transactions/presentation/widgets/quick_add_amount_field.dart';
import 'package:fincent/features/transactions/presentation/widgets/quick_add_panel_switcher.dart';
import 'package:fincent/features/transactions/presentation/widgets/quick_add_pickers_row.dart';
import 'package:fincent/features/wallets/data/wallet_model.dart';

void main() {
  final wallets = <WalletModel>[
    const WalletModel(id: 1, name: 'BCA', type: 'Bank', balance: 500000, createdAt: '2026-01-01'),
    const WalletModel(id: 2, name: 'GoPay', type: 'E-Wallet', balance: 150000, createdAt: '2026-01-01'),
  ];
  final categories = <CategoryModel>[
    const CategoryModel(id: 10, name: 'Food', type: 'expense', iconName: 'restaurant', colorHex: '#E11D48'),
    const CategoryModel(id: 11, name: 'Transport', type: 'expense', iconName: 'directions_car', colorHex: '#4F46E5'),
  ];

  Widget buildHarness() {
    var type = 'expense';
    var digits = '';
    var panel = QuickAddPanel.numpad;
    WalletModel? wallet = wallets.first;
    WalletModel? toWallet = wallets.last;
    CategoryModel? category = categories.first;

    return MaterialApp(
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) {
            final amount = int.tryParse(digits) ?? 0;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                QuickAddAmountField(
                  amount: amount,
                  type: type,
                  isActive: panel == QuickAddPanel.numpad,
                  onTap: () => setState(() => panel = QuickAddPanel.numpad),
                ),
                QuickAddPickersRow(
                  type: type,
                  activePanel: panel,
                  selectedWallet: wallet,
                  selectedToWallet: toWallet,
                  selectedCategory: category,
                  onTapWallet: () => setState(() => panel = QuickAddPanel.wallet),
                  onTapToWallet: () => setState(() => panel = QuickAddPanel.destinationWallet),
                  onSwapWallets: () => setState(() {
                    final tmp = wallet;
                    wallet = toWallet;
                    toWallet = tmp;
                  }),
                  onTapCategory: () => setState(() => panel = QuickAddPanel.category),
                ),
                QuickAddPanelSwitcher(
                  activePanel: panel,
                  wallets: wallets,
                  categories: categories,
                  selectedWallet: wallet,
                  selectedToWallet: toWallet,
                  selectedCategory: category,
                  onDigit: (d) => setState(() => digits = '$digits$d'),
                  onTripleZero: () => setState(() => digits = '${digits}000'),
                  onBackspace: () => setState(() {
                    if (digits.isNotEmpty) {
                      digits = digits.substring(0, digits.length - 1);
                    }
                  }),
                  onClearAmount: () => setState(() => digits = ''),
                  onSelectCategory: (c) => setState(() {
                    category = c;
                    panel = QuickAddPanel.numpad;
                  }),
                  onSelectWallet: (w) => setState(() {
                    wallet = w;
                    panel = QuickAddPanel.numpad;
                  }),
                  onSelectToWallet: (w) => setState(() {
                    toWallet = w;
                    panel = QuickAddPanel.numpad;
                  }),
                ),
                TextButton(
                  onPressed: () => setState(() => type = 'transfer'),
                  child: const Text('SwitchTransfer'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  testWidgets('Input Switcher toggles numpad, category, wallet, and auto-returns', (tester) async {
    await tester.pumpWidget(buildHarness());

    // Default panel is numpad.
    expect(find.text('000'), findsOneWidget);
    await tester.tap(find.text('5'));
    await tester.pump();
    await tester.tap(find.text('0'));
    await tester.tap(find.text('000'));
    await tester.pump();
    expect(find.text('50.000'), findsOneWidget);

    // Tap Category pill -> shows Category panel, hides numpad.
    await tester.tap(find.text('Food'));
    await tester.pumpAndSettle();
    expect(find.text('Transport'), findsOneWidget);
    expect(find.text('000'), findsNothing);

    // Select Category -> auto-returns to numpad.
    await tester.tap(find.text('Transport'));
    await tester.pumpAndSettle();
    expect(find.text('000'), findsOneWidget);

    // Tap Wallet pill -> shows Wallet panel, hides numpad.
    await tester.tap(find.text('BCA'));
    await tester.pumpAndSettle();
    expect(find.text('GoPay'), findsOneWidget);
    expect(find.text('000'), findsNothing);

    // Tap Amount area -> returns to numpad.
    await tester.tap(find.text('50.000'));
    await tester.pumpAndSettle();
    expect(find.text('000'), findsOneWidget);

    // Switch to Transfer -> tap To Wallet -> opens destinationWallet and auto-returns.
    await tester.tap(find.text('SwitchTransfer'));
    await tester.pump();
    await tester.tap(find.text('GoPay'));
    await tester.pumpAndSettle();
    expect(find.text('BCA'), findsNWidgets(2)); // From pill + list item
    await tester.tap(find.text('BCA').last);
    await tester.pumpAndSettle();
    expect(find.text('000'), findsOneWidget);
  });

  testWidgets('QuickAddAmountField handles 12-digit numbers on narrow width without overflow', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 280,
            child: QuickAddAmountField(
              amount: 999999999999,
              type: 'expense',
              isActive: true,
              onTap: () {},
            ),
          ),
        ),
      ),
    );
    expect(find.text('999.999.999.999'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
