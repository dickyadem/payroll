import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ── Core palette: deep navy + luminous cyan ──
  static const Color primaryColor = Color(0xFF0EA5E9);    // sky-500
  static const Color secondaryColor = Color(0xFF0284C7);  // sky-600
  static const Color accentColor = Color(0xFF38BDF8);      // sky-400
  static const Color accentGold = Color(0xFFFBBF24);       // amber-400

  static const Color successColor = Color(0xFF10B981);     // emerald-500
  static const Color warningColor = Color(0xFFF59E0B);     // amber-500
  static const Color dangerColor = Color(0xFFEF4444);      // red-500

  // ── Dark surfaces ──
  static const Color surface0 = Color(0xFF0B0F1A);         // deepest
  static const Color surface1 = Color(0xFF111827);         // base bg
  static const Color surface2 = Color(0xFF1F2937);         // card
  static const Color surface3 = Color(0xFF374151);         // elevated
  static const Color surfaceBorder = Color(0xFF374151);

  // ── Text ──
  static const Color textPrimary = Color(0xFFF9FAFB);
  static const Color textSecondary = Color(0xFF9CA3AF);
  static const Color textTertiary = Color(0xFF6B7280);

  // ── Glow / accent overlays ──
  static Color glowCyan = primaryColor.withAlpha(40);
  static Color glowGold = accentGold.withAlpha(30);

  static ThemeData get darkTheme {
    final baseText = GoogleFonts.plusJakartaSansTextTheme(
      ThemeData.dark().textTheme,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: surface1,
      canvasColor: surface2,
      colorSchemeSeed: primaryColor,

      textTheme: baseText.copyWith(
        displayLarge: GoogleFonts.spaceGrotesk(
          fontSize: 40, fontWeight: FontWeight.w700, color: textPrimary,
          letterSpacing: -1.5,
        ),
        headlineLarge: GoogleFonts.spaceGrotesk(
          fontSize: 28, fontWeight: FontWeight.w700, color: textPrimary,
          letterSpacing: -0.5,
        ),
        headlineMedium: GoogleFonts.spaceGrotesk(
          fontSize: 22, fontWeight: FontWeight.w600, color: textPrimary,
        ),
        titleLarge: GoogleFonts.plusJakartaSans(
          fontSize: 18, fontWeight: FontWeight.w600, color: textPrimary,
        ),
        titleMedium: GoogleFonts.plusJakartaSans(
          fontSize: 15, fontWeight: FontWeight.w600, color: textPrimary,
        ),
        bodyLarge: GoogleFonts.plusJakartaSans(
          fontSize: 15, color: textSecondary,
        ),
        bodyMedium: GoogleFonts.plusJakartaSans(
          fontSize: 13, color: textSecondary,
        ),
        labelLarge: GoogleFonts.plusJakartaSans(
          fontSize: 13, fontWeight: FontWeight.w600, color: textPrimary,
          letterSpacing: 0.3,
        ),
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: surface0,
        surfaceTintColor: Colors.transparent,
        foregroundColor: textPrimary,
        elevation: 0,
        titleTextStyle: GoogleFonts.spaceGrotesk(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: textPrimary,
          letterSpacing: -0.3,
        ),
        shape: const Border(
          bottom: BorderSide(color: surfaceBorder, width: 0.5),
        ),
      ),

      cardTheme: CardThemeData(
        elevation: 0,
        color: surface2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: surfaceBorder, width: 0.5),
        ),
        margin: EdgeInsets.zero,
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: surface0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
          elevation: 0,
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: textSecondary,
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 13, fontWeight: FontWeight.w600,
          ),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface2,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: surfaceBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: surfaceBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: primaryColor, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        labelStyle: GoogleFonts.plusJakartaSans(
          color: textSecondary, fontSize: 13,
        ),
        hintStyle: GoogleFonts.plusJakartaSans(
          color: textTertiary, fontSize: 13,
        ),
      ),

      dividerTheme: const DividerThemeData(
        color: surfaceBorder,
        thickness: 0.5,
      ),

      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primaryColor,
        foregroundColor: surface0,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: surface3,
        contentTextStyle: GoogleFonts.plusJakartaSans(
          color: textPrimary, fontSize: 13,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        behavior: SnackBarBehavior.floating,
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: surface2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: surfaceBorder, width: 0.5),
        ),
        titleTextStyle: GoogleFonts.spaceGrotesk(
          fontSize: 18, fontWeight: FontWeight.w700, color: textPrimary,
        ),
      ),

      dataTableTheme: DataTableThemeData(
        headingTextStyle: GoogleFonts.plusJakartaSans(
          fontWeight: FontWeight.w700,
          fontSize: 12,
          color: textSecondary,
          letterSpacing: 0.5,
        ),
        dataTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 13,
          color: textPrimary,
        ),
        headingRowColor: WidgetStateProperty.all(surface2),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: surfaceBorder, width: 0.5)),
        ),
      ),

      listTileTheme: ListTileThemeData(
        dense: true,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textColor: textSecondary,
        iconColor: textSecondary,
      ),

      datePickerTheme: DatePickerThemeData(
        backgroundColor: surface2,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: surface3,
        headerForegroundColor: textPrimary,
        dayStyle: GoogleFonts.plusJakartaSans(fontSize: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),

      dropdownMenuTheme: DropdownMenuThemeData(
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: surface2,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: surfaceBorder),
          ),
        ),
      ),
    );
  }
}

// ── Reusable decoration helpers ──
class AppDecorations {
  static BoxDecoration glassCard({Color? borderColor}) => BoxDecoration(
        color: AppTheme.surface2.withAlpha(200),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: borderColor ?? AppTheme.surfaceBorder.withAlpha(128),
          width: 0.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(40),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      );

  static BoxDecoration glowBorder(Color color) => BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withAlpha(100), width: 1),
        boxShadow: [
          BoxShadow(color: color.withAlpha(30), blurRadius: 20, spreadRadius: -4),
        ],
      );

  static LinearGradient surfaceGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppTheme.surface1,
      AppTheme.surface2.withAlpha(180),
    ],
  );
}
