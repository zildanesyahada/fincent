import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';

/// Opens a clean bottom-sheet list picker without jumping to another page.
Future<T?> showSelectionSheet<T>(
  BuildContext context, {
  required String title,
  required List<T> items,
  required String Function(T) labelBuilder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: AppColors.surface,
    builder: (sheetCtx) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.symmetric(vertical: 12),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          for (final item in items)
            ListTile(
              title: Text(
                labelBuilder(item),
                style: GoogleFonts.poppins(fontSize: 14),
              ),
              onTap: () => Navigator.pop(sheetCtx, item),
            ),
        ],
      ),
    ),
  );
}
