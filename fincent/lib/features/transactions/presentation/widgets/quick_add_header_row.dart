import 'package:flutter/material.dart';

import 'quick_add_type_switcher.dart';

/// Top bar of the Quick Add sheet with close button and transaction type tabs.
class QuickAddHeaderRow extends StatelessWidget {
  const QuickAddHeaderRow({
    super.key,
    required this.selectedType,
    required this.onClose,
    required this.onTypeChanged,
  });

  final String selectedType;
  final VoidCallback onClose;
  final ValueChanged<String> onTypeChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: onClose,
          icon: const Icon(Icons.close_rounded, size: 22),
        ),
        Expanded(
          child: Center(
            child: QuickAddTypeSwitcher(
              selectedType: selectedType,
              onChanged: onTypeChanged,
            ),
          ),
        ),
        const SizedBox(width: 40),
      ],
    );
  }
}
