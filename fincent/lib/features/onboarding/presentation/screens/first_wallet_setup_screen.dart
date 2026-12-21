import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/navigation/app_page_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/idr_input_formatter.dart';
import '../../../wallets/data/wallet_repository.dart';
import '../widgets/wallet_preset_row.dart';
import '../widgets/wallet_setup_footer.dart';
import '../widgets/wallet_setup_form_card.dart';

/// First Wallet Setup screen matching FigCraft `01.3 - First Wallet Setup`.
class FirstWalletSetupScreen extends StatefulWidget {
  const FirstWalletSetupScreen({super.key});

  @override
  State<FirstWalletSetupScreen> createState() => _FirstWalletSetupScreenState();
}

class _FirstWalletSetupScreenState extends State<FirstWalletSetupScreen> {
  final TextEditingController _nameController = TextEditingController(text: 'BCA');
  final TextEditingController _balanceController = TextEditingController(text: '2.500.000');
  final WalletRepository _walletRepository = WalletRepository();
  String _selectedType = 'Bank';
  bool _isSaving = false;

  int get parsedInitialBalance =>
      ThousandsSeparatorInputFormatter.parseToInt(_balanceController.text);

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  void _applyPreset(WalletPresetOption preset) {
    setState(() {
      _nameController.text = preset.label;
      _selectedType = preset.type;
    });
  }

  Future<void> _finishOnboarding({bool skip = false}) async {
    if (_isSaving) return;
    if (!skip) {
      setState(() => _isSaving = true);
      try {
        await _walletRepository.createFirstWallet(
          name: _nameController.text,
          type: _selectedType,
          balance: parsedInitialBalance,
        );
      } finally {
        if (mounted) setState(() => _isSaving = false);
      }
    }
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      AppPageRoutes.dashboardEnterRoute<void>(const AppShell()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: AppConstants.spaceXl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: AppConstants.spaceSm),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: () => Navigator.of(context).maybePop(),
                          icon: const Icon(
                            Icons.arrow_back_rounded,
                            size: 20,
                            color: Color(0xFF0F2B48),
                          ),
                        ),
                        TextButton(
                          onPressed: () => _finishOnboarding(skip: true),
                          child: Text(
                            'Skip for now',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppConstants.spaceMd),
                    Text(
                      'Set Up Your First Wallet',
                      style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Add your main account or cash so your dashboard is ready right away.',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        height: 1.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppConstants.spaceLg),
                    WalletSetupFormCard(
                      nameController: _nameController,
                      balanceController: _balanceController,
                      selectedType: _selectedType,
                      onTypeChanged: (type) => setState(() => _selectedType = type),
                    ),
                    const SizedBox(height: AppConstants.spaceLg),
                    WalletPresetRow(onSelectPreset: _applyPreset),
                  ],
                ),
              ),
            ),
            WalletSetupFooter(onPressed: () => _finishOnboarding()),
          ],
        ),
      ),
    );
  }
}
