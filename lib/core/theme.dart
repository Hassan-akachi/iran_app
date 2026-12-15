import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// The Ìran palette from the logo work: adire indigo, kola ochre, cotton.
/// Brand colours stay the same in light and dark mode; neutrals come from the theme's ColorScheme.
class IranColors {
  static const indigo = Color(0xFF1E2A5A);
  static const ochre = Color(0xFFE0A63A);
  static const ochreText = Color(0xFFB7791F); // darker ochre that passes contrast on white
  static const cotton = Color(0xFFF5F2EC);
  static const night = Color(0xFF14161E); // dark-mode background
  static const ink = Color(0xFF1B1F2A);
  /// Secondary text. Chosen to read on both white (4.6:1) and the dark background (4.3:1).
  static const muted = Color(0xFF737A88);
  static const line = Color(0xFFE4DED3);
  static const connector = Color(0xFF9A8F7C);
  static const marriedIn = Color(0xFFEBD7AE);
  static const deceased = Color(0xFF8A8478);
}

ThemeData buildTheme({bool dark = false}) {
  final scheme = dark
      ? ColorScheme.fromSeed(
          seedColor: IranColors.indigo,
          brightness: Brightness.dark,
          secondary: IranColors.ochre,
          surface: const Color(0xFF1D2030),
        )
      : ColorScheme.fromSeed(
          seedColor: IranColors.indigo,
          primary: IranColors.indigo,
          secondary: IranColors.ochre,
          surface: Colors.white,
        );
  final base = ThemeData(colorScheme: scheme, useMaterial3: true);
  final body = GoogleFonts.interTextTheme(base.textTheme);
  final headings = GoogleFonts.plusJakartaSansTextTheme(base.textTheme);

  return base.copyWith(
    scaffoldBackgroundColor: dark ? IranColors.night : IranColors.cotton,
    textTheme: body
        .copyWith(
          headlineLarge: headings.headlineLarge?.copyWith(fontWeight: FontWeight.w800, color: scheme.primary),
          headlineMedium: headings.headlineMedium?.copyWith(fontWeight: FontWeight.w800, color: scheme.primary),
          headlineSmall: headings.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          titleLarge: headings.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        )
        // Inter and Plus Jakarta Sans have no Arabic letters: fall back to Noto Sans Arabic
        // (phones have a system Arabic font, the web build doesn't).
        .apply(fontFamilyFallback: [GoogleFonts.notoSansArabic().fontFamily!]),
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: 1,
    ),
    cardTheme: CardThemeData(
      color: scheme.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        side: BorderSide(color: dark ? scheme.outlineVariant : IranColors.line),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: dark ? scheme.surfaceContainerHighest : Colors.white,
      border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
    ),
  );
}
