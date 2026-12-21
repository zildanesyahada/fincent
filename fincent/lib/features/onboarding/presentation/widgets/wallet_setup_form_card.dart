import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/idr_input_formatter.dart';
import 'wallet_type_selector.dart';

/// Form card for configuring the user's first wallet (FigCraft `01.3`).
class WalletSetupFormCard extends StatelessWidget {
  const WalletSetupFormCard({
    super.key,
    required this.nameController,
    required this.balanceController,
    required this.selectedType,
    required this.onTypeChanged,
  });

  final TextEditingController nameController;
  final TextEditingController balanceController;
  final String selectedType;
  final ValueChanged<String> onTypeChanged;

  @override
  Widget build(BuildContext context) {
    final labelStyle = GoogleFonts.poppins(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: const Color(0xFF334155),
    );
    final balanceStyle = GoogleFonts.poppins(
      fontSize: 24,
      fontWeight: FontWeight.w700,
      color: AppColors.textPrimary,
      fontFeatures: AppTextStyles.tabularFigures,
    );

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Wallet Name', style: labelStyle),
          const SizedBox(height: 6),
          TextField(
            controller: nameController,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            decoration: _inputDecoration(
              prefixIcon: const Icon(
                Icons.shield_outlined,
                size: 16,
                color: Color(0xFF0F2B48),
              ),
            ),
          ),
          const SizedBox(height: AppConstants.spaceLg),
          Text('Wallet Type', style: labelStyle),
          const SizedBox(height: 6),
          WalletTypeSelector(
            selectedType: selectedType,
            onTypeChanged: onTypeChanged,
          ),
          const SizedBox(height: AppConstants.spaceLg),
          Text('Starting Balance', style: labelStyle),
          const SizedBox(height: 6),
          TextField(
            controller: balanceController,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              ThousandsSeparatorInputFormatter(),
            ],
            style: balanceStyle,
            decoration: _inputDecoration(
              hintText: '0',
              prefixIcon: Padding(
                padding: const EdgeInsets.only(left: 14, right: 8),
                child: Text('Rp', style: balanceStyle),
              ),
              prefixIconConstraints: const BoxConstraints(
                minWidth: 0,
                minHeight: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration({
    Widget? prefixIcon,
    BoxConstraints? prefixIconConstraints,
    String? hintText,
  }) {
    return InputDecoration(
      filled: true,
      fillColor: AppColors.background,
      hintText: hintText,
      prefixIcon: prefixIcon,
      prefixIconConstraints: prefixIconConstraints,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }
}
