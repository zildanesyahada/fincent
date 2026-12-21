import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';

/// Note input + date picker row inside Quick Add modal sheet.
class QuickAddNoteDateRow extends StatelessWidget {
  const QuickAddNoteDateRow({
    super.key,
    required this.noteController,
    required this.noteFocusNode,
    required this.type,
    required this.selectedDate,
    required this.onPickDate,
    this.onNoteSubmitted,
  });

  final TextEditingController noteController;
  final FocusNode noteFocusNode;
  final String type;
  final DateTime selectedDate;
  final VoidCallback onPickDate;
  final VoidCallback? onNoteSubmitted;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: noteController,
            focusNode: noteFocusNode,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => onNoteSubmitted?.call(),
            style: GoogleFonts.poppins(fontSize: 13),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.edit_outlined, size: 16),
              hintText: type == 'transfer'
                  ? 'Top up e-wallet...'
                  : 'Add a note...',
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        OutlinedButton.icon(
          onPressed: onPickDate,
          icon: const Icon(Icons.calendar_today_outlined, size: 15),
          label: Text(
            DateFormat('MMM d', 'en_US').format(selectedDate),
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
