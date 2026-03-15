import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/app_theme.dart';

Future<bool?> showFormDialog({
  required BuildContext context,
  required String title,
  required List<Widget> fields,
  required Future<String?> Function() onSubmit,
  String submitText = 'Simpan',
}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black.withAlpha(180),
    builder: (ctx) {
      bool saving = false;
      final screenWidth = MediaQuery.of(ctx).size.width;
      final dialogWidth = screenWidth < 600
          ? screenWidth * 0.92
          : screenWidth < 900
              ? 480.0
              : 540.0;

      return StatefulBuilder(
        builder: (ctx, setState) {
          return AlertDialog(
            backgroundColor: AppTheme.surface2,
            insetPadding: screenWidth < 600
                ? const EdgeInsets.symmetric(horizontal: 12, vertical: 24)
                : const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(
                  color: AppTheme.surfaceBorder, width: 0.5),
            ),
            title: Text(title,
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                )),
            content: SizedBox(
              width: dialogWidth,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: fields,
                ),
              ),
            ),
            actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
            actions: [
              TextButton(
                onPressed: saving ? null : () => Navigator.pop(ctx, false),
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.textTertiary,
                ),
                child: Text('Batal',
                    style: GoogleFonts.plusJakartaSans(fontSize: 13)),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: saving
                    ? null
                    : () async {
                        setState(() => saving = true);
                        final error = await onSubmit();
                        if (error == null) {
                          if (ctx.mounted) Navigator.pop(ctx, true);
                        } else {
                          if (ctx.mounted) {
                            ScaffoldMessenger.of(ctx).showSnackBar(
                              SnackBar(
                                content: Text(error),
                                backgroundColor: AppTheme.dangerColor,
                              ),
                            );
                          }
                          setState(() => saving = false);
                        }
                      },
                child: saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : Text(submitText,
                        style: GoogleFonts.plusJakartaSans(fontSize: 13)),
              ),
            ],
          );
        },
      );
    },
  );
}

Future<bool?> showConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  String confirmText = 'Hapus',
  Color confirmColor = AppTheme.dangerColor,
}) {
  return showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withAlpha(180),
    builder: (ctx) => AlertDialog(
      backgroundColor: AppTheme.surface2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppTheme.surfaceBorder, width: 0.5),
      ),
      title: Text(title,
          style: GoogleFonts.spaceGrotesk(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
          )),
      content: Text(message,
          style: GoogleFonts.plusJakartaSans(
              color: AppTheme.textSecondary, fontSize: 13)),
      actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          style: TextButton.styleFrom(foregroundColor: AppTheme.textTertiary),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: confirmColor,
            foregroundColor: Colors.white,
          ),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmText),
        ),
      ],
    ),
  );
}

class FormFieldGap extends StatelessWidget {
  const FormFieldGap({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox(height: 16);
}
