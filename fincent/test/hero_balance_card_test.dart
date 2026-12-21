import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fincent/features/home/presentation/widgets/hero_balance_card.dart';

void main() {
  testWidgets('HeroBalanceCard masks only Total Balance when isMasked is true', (tester) async {
    var masked = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return HeroBalanceCard(
                totalBalance: 18750000,
                monthlyIncome: 12000000,
                monthlyExpense: 3250000,
                isMasked: masked,
                onToggleMask: () => setState(() => masked = !masked),
              );
            },
          ),
        ),
      ),
    );

    expect(find.text('Rp 18.750.000'), findsOneWidget);
    expect(find.text('+Rp 12.000.000'), findsOneWidget);
    expect(find.text('-Rp 3.250.000'), findsOneWidget);
    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);

    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pump();

    expect(find.text('Rp ••••••••'), findsOneWidget);
    expect(find.text('Rp 18.750.000'), findsNothing);
    expect(find.text('+Rp 12.000.000'), findsOneWidget);
    expect(find.text('-Rp 3.250.000'), findsOneWidget);
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
  });
}
