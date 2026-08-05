import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color gold = Color(0xFFFFB300);
  static const Color goldDark = Color(0xFFC98A00);
  static const Color goldLight = Color(0xFFFFE54C);
  static const Color cyan = Color(0xFF00BCD4);
  static const Color cyanDark = Color(0xFF0097A7);
  static const Color cyanLight = Color(0xFFB2EBF2);
  static const Color darkTeal = Color(0xFF1F5C6D);
  static const Color black = Color(0xFF1A1A1A);
  static const Color blackLight = Color(0xFF2C2C2C);

  static TextTheme _textTheme(ColorScheme colorScheme) {
    final base = GoogleFonts.poppinsTextTheme(
      TextTheme(
        displayLarge: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold, letterSpacing: -0.5),
        displayMedium: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, letterSpacing: -0.4),
        displaySmall: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        headlineMedium: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        headlineSmall: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        titleLarge: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        titleMedium: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        titleSmall: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        bodyLarge: const TextStyle(fontSize: 15, fontWeight: FontWeight.w400, height: 1.4),
        bodyMedium: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400, height: 1.4),
        bodySmall: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w400),
        labelLarge: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        labelMedium: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
      ),
    );
    return base;
  }

  static ThemeData light() {
    final colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: cyan,
      onPrimary: Colors.white,
      primaryContainer: cyanLight,
      onPrimaryContainer: const Color(0xFF00363A),
      secondary: black,
      onSecondary: Colors.white,
      secondaryContainer: const Color(0xFFE0E0E0),
      onSecondaryContainer: black,
      tertiary: cyanDark,
      onTertiary: Colors.white,
      surface: Colors.white,
      onSurface: black,
      surfaceContainerHighest: const Color(0xFFF5F5F5),
      onSurfaceVariant: const Color(0xFF6B6B6B),
      outline: const Color(0xFFBDBDBD),
      error: const Color(0xFFBA1A1A),
      onError: Colors.white,
    );
    return _buildTheme(colorScheme);
  }

  static ThemeData dark() {
    final colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: cyan,
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFF004D54),
      onPrimaryContainer: cyanLight,
      secondary: Colors.white,
      onSecondary: black,
      secondaryContainer: const Color(0xFF3A3A3A),
      onSecondaryContainer: Colors.white,
      tertiary: cyanLight,
      onTertiary: black,
      surface: const Color(0xFF121212),
      onSurface: Colors.white,
      surfaceContainerHighest: const Color(0xFF2C2C2C),
      onSurfaceVariant: const Color(0xFFB0B0B0),
      outline: const Color(0xFF6B6B6B),
      error: const Color(0xFFFFB4AB),
      onError: const Color(0xFF690005),
    );
    return _buildTheme(colorScheme);
  }

  static ThemeData _buildTheme(ColorScheme colorScheme) {
    final isDark = colorScheme.brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      textTheme: _textTheme(colorScheme),
      scaffoldBackgroundColor: colorScheme.surface,
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        titleTextStyle: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: colorScheme.onSurface),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        type: BottomNavigationBarType.fixed,
        elevation: 8,
        backgroundColor: isDark ? colorScheme.surfaceContainerHighest : colorScheme.surface,
        selectedItemColor: colorScheme.primary,
        unselectedItemColor: colorScheme.onSurfaceVariant,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        color: isDark ? colorScheme.surfaceContainerHighest : colorScheme.surface,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
          textStyle: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.primary,
          side: BorderSide(color: colorScheme.primary),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
          textStyle: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.outline.withAlpha(120)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      chipTheme: ChipThemeData(
        selectedColor: colorScheme.primary,
        labelStyle: TextStyle(color: colorScheme.onPrimary),
        side: BorderSide(color: colorScheme.outline),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        secondarySelectedColor: colorScheme.primaryContainer,
        disabledColor: colorScheme.surfaceContainerHighest,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? colorScheme.surfaceContainerHighest : blackLight,
        contentTextStyle: GoogleFonts.poppins(color: isDark ? colorScheme.onSurface : Colors.white, fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        actionTextColor: cyanLight,
      ),
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 8,
        backgroundColor: colorScheme.surface,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        showDragHandle: true,
      ),
      dividerTheme: DividerThemeData(color: colorScheme.outline.withAlpha(80), thickness: 1),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        iconColor: colorScheme.onSurfaceVariant,
        titleTextStyle: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w500, color: colorScheme.onSurface),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colorScheme.primary,
        linearTrackColor: colorScheme.surfaceContainerHighest,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
