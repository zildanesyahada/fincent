import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

/// In-place numeric keypad for entering IDR transaction amounts.
class QuickAddNumpadPanel extends StatelessWidget {
  const QuickAddNumpadPanel({
    super.key,
    required this.onDigit,
    required this.onTripleZero,
    required this.onBackspace,
    required this.onClear,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onTripleZero;
  final VoidCallback onBackspace;
  final VoidCallback onClear;

  static const _rows = [
    ['1', '2', '3'],
    ['4', '5', '6'],
    ['7', '8', '9'],
    ['000', '0', 'backspace'],
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (final row in _rows)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  for (var i = 0; i < row.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(
                      child: _NumpadKey(
                        value: row[i],
                        onTap: () => _handleTap(row[i]),
                        onLongPress: row[i] == 'backspace' ? onClear : null,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }

  void _handleTap(String key) {
    if (key == 'backspace') {
      onBackspace();
    } else if (key == '000') {
      onTripleZero();
    } else {
      onDigit(key);
    }
  }
}

class _NumpadKey extends StatelessWidget {
  const _NumpadKey({
    required this.value,
    required this.onTap,
    this.onLongPress,
  });

  final String value;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final isBackspace = value == 'backspace';
    return Material(
      color: isBackspace ? AppColors.surfaceSubtle : AppColors.background,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.borderSubtle),
          ),
          child: isBackspace
              ? const Icon(
                  Icons.backspace_outlined,
                  size: 20,
                  color: AppColors.textPrimary,
                )
              : Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: value == '000' ? 17 : 20,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    fontFeatures: AppTextStyles.tabularFigures,
                  ),
                ),
        ),
      ),
    );
  }
}
