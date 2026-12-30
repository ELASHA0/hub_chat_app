import 'package:flutter/material.dart';

/// Navy, Slate Navy, Teal, Mint, Ice White, and Charcoal palette and Material 3
/// theme definitions for the app.
class AppColors {
  AppColors._();

  // Core Brand Palette
  static const Color navy = Color(0xFF101C2C); // Primary
  static const Color slateNavy = Color(0xFF1B2A3C); // Secondary
  static const Color teal = Color(0xFF1C9C91); // Accent
  static const Color tealDark = Color(0xFF157A71);
  static const Color mint = Color(0xFF65D6C6); // Highlight
  static const Color iceWhite = Color(0xFFF4F7FA); // Background
  static const Color charcoal = Color(0xFF263547); // Text

  // Sidebar tokens
  static const Color sidebarBg = slateNavy;
  static const Color sidebarHeader = navy;
  static const Color sidebarDivider = Color(0xFF293B50);
  static const Color sidebarHover = Color(0xFF24364B);
  static const Color sidebarActive = teal;
  static const Color sidebarText = Color(0xFFB8C7D6);
  static const Color sidebarTextBright = Color(0xFFFFFFFF);
  static const Color sidebarIcon = Color(0xFF8FA3B8);

  // Primary semantic aliases
  static const Color primary = navy;
  static const Color accent = teal;
  static const Color unreadBadge = mint;
  static const Color unreadBadgeText = navy;
  static const Color unreadBadgeOnLight = teal;
  static const Color online = mint;
  static const Color away = Color(0xFFF2C14E);
  static const Color offline = Color(0xFF7B8FA3);

  // Light surface palette
  static const Color surface = Color(0xFFFFFFFF);
  static const Color background = iceWhite;
  static const Color composerFill = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFDCE4EC);
  static const Color borderStrong = Color(0xFFBCC9D6);
  static const Color hoverRow = Color(0xFFECF2F7);
  static const Color searchHighlight = Color(0xFFBDF5EC);
  static const Color searchHighlightActive = mint;

  // Typography colors
  static const Color textPrimary = charcoal;
  static const Color textSecondary = Color(0xFF56687C);
  static const Color textMuted = Color(0xFF8092A5);

  // Feedback colors
  static const Color error = Color(0xFFD64550);
  static const Color errorSurface = Color(0xFFFDF1F2);
  static const Color infoSurface = Color(0xFFE8F7F5);
}

/// Builds the application's [ThemeData].
class AppTheme {
  AppTheme._();

  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.teal,
      primary: AppColors.navy,
      secondary: AppColors.teal,
      tertiary: AppColors.mint,
      surface: AppColors.surface,
      error: AppColors.error,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.iceWhite,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.charcoal,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.borderStrong),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.borderStrong),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.teal, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.error, width: 1.8),
        ),
        hintStyle: const TextStyle(color: AppColors.textMuted),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.navy,
        contentTextStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}
