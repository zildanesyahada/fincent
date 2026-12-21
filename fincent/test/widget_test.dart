import 'package:fincent/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Full onboarding flow leads to Home shell', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const FincentApp());

    // 01.1 - Splash Screen (clean lockup, no spinner)
    expect(find.text('Fincent'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2000));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    // 01.2 - Getting Started
    expect(find.text('Track Better,'), findsOneWidget);
    expect(find.text('Save Smarter'), findsOneWidget);
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    // 01.3 - First Wallet Setup
    expect(find.text('Set Up Your First Wallet'), findsOneWidget);
    await tester.tap(find.text('GoPay'));
    await tester.pump();
    expect(find.text('GoPay'), findsOneWidget);

    await tester.tap(find.text('Start Tracking'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    // AppShell (Home Dashboard)
    expect(find.text('Home Dashboard'), findsOneWidget);
  });
}
