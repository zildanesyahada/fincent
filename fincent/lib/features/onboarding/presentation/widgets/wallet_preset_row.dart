import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';

/// Quick wallet preset descriptor for First Wallet Setup.
class WalletPresetOption {
  const WalletPresetOption({
    required this.label,
    required this.type,
    required this.icon,
  });

  final String label;
  final String type;
  final IconData icon;
}

/// Row of quick-pick wallet presets matching FigCraft `01.3`.
class WalletPresetRow extends StatelessWidget {
  const WalletPresetRow({super.key, required this.onSelectPreset});

  final ValueChanged<WalletPresetOption> onSelectPreset;

  static const List<WalletPresetOption> _presets = [
    WalletPresetOption(
      label: 'Cash',
      type: 'Cash',
      icon: Icons.layers_outlined,
    ),
    WalletPresetOption(
      label: 'GoPay',
      type: 'E-Wallet',
      icon: Icons.smartphone_rounded,
    ),
    WalletPresetOption(
      label: 'Jago',
      type: 'Bank',
      icon: Icons.language_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Or start with a preset:',
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            for (var i = 0; i < _presets.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: _PresetButton(
                  option: _presets[i],
                  onTap: () => onSelectPreset(_presets[i]),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _PresetButton extends StatelessWidget {
  const _PresetButton({required this.option, required this.onTap});

  final WalletPresetOption option;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppConstants.radiusMd),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        child: Container(
          height: 44,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppConstants.radiusMd),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(option.icon, size: 15, color: const Color(0xFF0F2B48)),
              const SizedBox(width: 6),
              Text(
                option.label,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
