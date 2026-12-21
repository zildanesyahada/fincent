import 'package:flutter/material.dart';

import 'nav_bar_item.dart';
import 'notched_nav_painter.dart';
import 'quick_add_fab.dart';

/// Fixed notched bottom navigation bar matching FigCraft `02.1 - Home Dashboard`.
///
/// Tab order: `Home` | `Transactions` | `[+]` | `Analytics` | `Wallets`.
class MainBottomNav extends StatelessWidget {
  const MainBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.onQuickAdd,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final VoidCallback onQuickAdd;

  static const double _barHeight = 76;
  static const double _fabSize = 56;
  static const double _fabProtrusion = 28;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return SizedBox(
      height: _barHeight + bottomInset,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          Positioned.fill(
            child: CustomPaint(painter: const NotchedNavPainter()),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: _barHeight,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  NavBarItem(
                    icon: Icons.home_outlined,
                    label: 'Home',
                    selected: currentIndex == 0,
                    onTap: () => onTap(0),
                  ),
                  NavBarItem(
                    icon: Icons.format_list_bulleted_rounded,
                    label: 'Transactions',
                    selected: currentIndex == 1,
                    onTap: () => onTap(1),
                  ),
                  const Expanded(child: SizedBox.shrink()),
                  NavBarItem(
                    icon: Icons.bar_chart_rounded,
                    label: 'Analytics',
                    selected: currentIndex == 2,
                    onTap: () => onTap(2),
                  ),
                  NavBarItem(
                    icon: Icons.account_balance_wallet_outlined,
                    label: 'Wallets',
                    selected: currentIndex == 3,
                    onTap: () => onTap(3),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: -_fabProtrusion,
            width: _fabSize,
            height: _fabSize,
            child: QuickAddFab(onPressed: onQuickAdd),
          ),
        ],
      ),
    );
  }
}
