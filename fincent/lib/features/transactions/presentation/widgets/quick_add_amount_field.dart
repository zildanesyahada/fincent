import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/idr_input_formatter.dart';

/// Tappable IDR nominal display with a sharp custom blinking cursor.
class QuickAddAmountField extends StatelessWidget {
  const QuickAddAmountField({
    super.key,
    required this.amount,
    required this.type,
    required this.isActive,
    required this.onTap,
  });

  final int amount;
  final String type;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hintLabel = type == 'transfer' ? 'No transfer fee' : 'Enter amount';
    final hasValue = amount > 0;
    final formatted = hasValue ? ThousandsSeparatorInputFormatter.formatDigits(amount) : '0';
    final baseStyle = GoogleFonts.poppins(
      fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: -0.8,
      color: AppColors.textPrimary, fontFeatures: AppTextStyles.tabularFigures,
    );

    return GestureDetector(
      onTap: onTap, behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primarySoft.withValues(alpha: 0.45) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isActive ? AppColors.primary : Colors.transparent, width: 1.5),
        ),
        child: Column(children: [
          Text(hintLabel, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: isActive ? AppColors.primary : AppColors.textSecondary)),
          const SizedBox(height: 4),
          SizedBox(width: double.infinity, child: Center(child: SingleChildScrollView(
            scrollDirection: Axis.horizontal, reverse: true,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text('Rp ', style: baseStyle),
              if (!hasValue) ...[
                _BlinkingCursor(visible: isActive),
                Text(formatted, style: baseStyle.copyWith(color: AppColors.textTertiary)),
              ] else ...[
                Text(formatted, style: baseStyle),
                _BlinkingCursor(visible: isActive),
              ],
            ]),
          ))),
        ]),
      ),
    );
  }
}

class _BlinkingCursor extends StatefulWidget {
  const _BlinkingCursor({required this.visible});

  final bool visible;

  @override
  State<_BlinkingCursor> createState() => _BlinkingCursorState();
}

class _BlinkingCursorState extends State<_BlinkingCursor> {
  Timer? _timer;
  bool _shown = true;

  @override
  void initState() {
    super.initState();
    _syncTimer();
  }

  @override
  void didUpdateWidget(covariant _BlinkingCursor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.visible != widget.visible) _syncTimer();
  }

  void _syncTimer() {
    _timer?.cancel();
    _timer = null;
    if (!widget.visible) {
      _shown = false;
      return;
    }
    _shown = true;
    _timer = Timer.periodic(const Duration(milliseconds: 530), (_) {
      if (mounted) setState(() => _shown = !_shown);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 2,
      height: 30,
      child: widget.visible
          ? AnimatedOpacity(
              duration: const Duration(milliseconds: 120),
              opacity: _shown ? 1 : 0,
              child: const ColoredBox(color: AppColors.primary),
            )
          : null,
    );
  }
}
