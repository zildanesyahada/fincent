import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/idr_input_formatter.dart';

/// Centered IDR nominal input with a permanent non-deletable `Rp` prefix.
class QuickAddAmountField extends StatelessWidget {
  const QuickAddAmountField({
    super.key,
    required this.controller,
    required this.type,
  });

  final TextEditingController controller;
  final String type;

  @override
  Widget build(BuildContext context) {
    final hintLabel = type == 'transfer' ? 'No transfer fee' : 'Enter amount';
    final amountStyle = GoogleFonts.poppins(
      fontSize: 32,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.8,
      color: AppColors.textPrimary,
      fontFeatures: AppTextStyles.tabularFigures,
    );

    return Column(
      children: [
        Text(
          hintLabel,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        IntrinsicWidth(
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.left,
            autofocus: true,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              ThousandsSeparatorInputFormatter(),
            ],
            style: amountStyle,
            decoration: InputDecoration(
              border: InputBorder.none,
              isDense: true,
              hintText: '0',
              hintStyle: amountStyle.copyWith(color: AppColors.textTertiary),
              prefixIcon: Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Text('Rp', style: amountStyle),
              ),
              prefixIconConstraints: const BoxConstraints(
                minWidth: 0,
                minHeight: 0,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
