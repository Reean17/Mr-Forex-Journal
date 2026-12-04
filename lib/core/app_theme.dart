import 'package:flutter/material.dart';

/// Tema aplikasi Forex Journal.
/// Menggunakan identitas visual Premium Dark Fintech.
class AppTheme {
  // Warna utama aplikasi
  static const Color background = Color(0xFF0B1120);
  static const Color surface = Color(0xFF151F32);
  static const Color surfaceLight = Color(0xFF1D2A40);

  static const Color accent = Color(0xFF00D09C);
  static const Color profit = Color(0xFF00D09C);
  static const Color loss = Color(0xFFFF5C70);

  static const Color textPrimary = Color(0xFFF1F5F9);
  static const Color textSecondary = Color(0xFF8492A6);

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: accent,
      brightness: Brightness.light,
    );

    return _base(
      scheme,
      isDark: false,
    );
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: accent,
      brightness: Brightness.dark,
    ).copyWith(
      primary: accent,
      onPrimary: background,
      secondary: const Color(0xFF38BDF8),
      surface: background,
      onSurface: textPrimary,
      error: loss,
      onError: Colors.white,
      surfaceContainerHighest: surfaceLight,
      outline: const Color(0xFF334155),
    );

    return _base(
      scheme,
      isDark: true,
    );
  }

  static ThemeData _base(
    ColorScheme scheme, {
    required bool isDark,
  }) {
    final Color bg = isDark ? background : const Color(0xFFF5F7FB);
    final Color card = isDark ? surface : Colors.white;
    final Color primaryText = isDark ? textPrimary : const Color(0xFF172033);
    final Color secondaryText =
        isDark ? textSecondary : const Color(0xFF64748B);

    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      canvasColor: bg,
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        foregroundColor: primaryText,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: primaryText,
          fontSize: 21,
          fontWeight: FontWeight.w700,
        ),
      ),
      textTheme: ThemeData(
        brightness: isDark ? Brightness.dark : Brightness.light,
      ).textTheme.apply(
            bodyColor: primaryText,
            displayColor: primaryText,
          ),
      cardColor: card,
      dividerColor: isDark ? const Color(0xFF263449) : const Color(0xFFE2E8F0),
      iconTheme: IconThemeData(
        color: isDark ? accent : const Color(0xFF287A80),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? surfaceLight : const Color(0xFFF1F5F9),
        hintStyle: TextStyle(color: secondaryText),
        labelStyle: TextStyle(color: secondaryText),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: accent,
            width: 1.5,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: background,
          padding: const EdgeInsets.symmetric(
            horizontal: 22,
            vertical: 15,
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: isDark ? accent : scheme.primary,
          side: BorderSide(
            color: isDark ? accent : scheme.primary,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: accent,
        foregroundColor: background,
        elevation: 5,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: card,
        indicatorColor: accent.withValues(alpha: 0.16),
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          return TextStyle(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color:
                states.contains(WidgetState.selected) ? accent : secondaryText,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          return IconThemeData(
            color:
                states.contains(WidgetState.selected) ? accent : secondaryText,
          );
        }),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: card,
        selectedItemColor: accent,
        unselectedItemColor: secondaryText,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedLabelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
