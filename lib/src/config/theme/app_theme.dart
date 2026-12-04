import 'package:flutter/material.dart';

/// One accent on neutral surfaces. Light and dark share the same hue.
abstract class AppTheme {
  static const Color accent = Color(0xFF3D4FE0);
  static const Color accentDark = Color(0xFFA3ADFF);

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness b) {
    final isDark = b == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: accent,
      brightness: b,
    ).copyWith(
      primary: isDark ? accentDark : accent,
      onPrimary: isDark ? const Color(0xFF11177A) : Colors.white,
      primaryContainer:
          isDark ? const Color(0xFF2A3396) : const Color(0xFFE1E4FF),
      onPrimaryContainer:
          isDark ? const Color(0xFFDDE0FF) : const Color(0xFF111A7A),
      surface: isDark ? const Color(0xFF121214) : const Color(0xFFF7F7F9),
      onSurface: isDark ? const Color(0xFFE6E6EA) : const Color(0xFF1B1B1F),
      onSurfaceVariant:
          isDark ? const Color(0xFFA9A9B2) : const Color(0xFF5F5F68),
      surfaceContainerLowest: isDark ? const Color(0xFF0E0E10) : Colors.white,
      surfaceContainerLow:
          isDark ? const Color(0xFF1A1A1D) : const Color(0xFFFFFFFF),
      surfaceContainer:
          isDark ? const Color(0xFF202024) : const Color(0xFFEFEFF3),
      surfaceContainerHigh:
          isDark ? const Color(0xFF2A2A2E) : const Color(0xFFE8E8ED),
      outlineVariant:
          isDark ? const Color(0xFF3A3A40) : const Color(0xFFE0E0E6),
    );

    final field = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide.none,
    );

    final tt = ThemeData(brightness: b, useMaterial3: true).textTheme;
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: tt.titleLarge?.copyWith(
            fontWeight: FontWeight.w600, color: scheme.onSurface),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLow,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainer,
        border: field,
        enabledBorder: field,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.error, width: 1.5),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: tt.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant),
    );
  }
}

/// Status chip colours that work on both themes.
class StatusStyle {
  final Color background;
  final Color foreground;
  const StatusStyle(this.background, this.foreground);

  static StatusStyle of(String status, ColorScheme s) {
    final dark = s.brightness == Brightness.dark;
    switch (status.toLowerCase()) {
      case 'closed':
        return StatusStyle(
            dark ? const Color(0xFF1F3A2A) : const Color(0xFFDDF3E4),
            dark ? const Color(0xFF8FDBA8) : const Color(0xFF17633A));
      case 'in process':
        return StatusStyle(
            dark ? const Color(0xFF3F3216) : const Color(0xFFFFF0CC),
            dark ? const Color(0xFFF2CF7A) : const Color(0xFF7A5200));
      default:
        return StatusStyle(s.primaryContainer, s.onPrimaryContainer);
    }
  }
}
