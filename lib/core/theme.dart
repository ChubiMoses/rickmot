import 'package:material_ui/material_ui.dart';

/// High-contrast color pair for bold collectible character cards.
class CardPalette {
  const CardPalette({
    required this.top,
    required this.bottom,
    required this.foreground,
    required this.mutedForeground,
  });

  final Color top;
  final Color bottom;
  final Color foreground;
  final Color mutedForeground;
}

class AppTheme {
  AppTheme._();

  // Portal-inspired brand palette.
  static const Color portalTeal = Color(0xFF00A896);
  static const Color portalLime = Color(0xFF97CE4C);
  static const Color pickleGreen = Color(0xFF147210);
  static const Color mortyYellow = Color(0xFFFDE000);
  static const Color aliveGreen = Color(0xFF22C55E);
  static const Color deadRed = Color(0xFFEF4444);
  static const Color unknownAmber = Color(0xFFF59E0B);

  static const String fontFamily = 'SFProDisplay';
  static const List<String> fontFamilyFallback = [
    '.AppleSystemUIFont',
    'SF Pro Text',
    'Roboto',
  ];

  static const List<CardPalette> cardPalettes = [
    // Pickle Rick green
    CardPalette(
      top: Color(0xFF1A8414),
      bottom: Color(0xFF0B4608),
      foreground: Colors.white,
      mutedForeground: Color(0xD9FFFFFF),
    ),
    // Morty electric yellow
    CardPalette(
      top: Color(0xFFFDE519),
      bottom: Color(0xFFF5C400),
      foreground: Color(0xFF1C1917),
      mutedForeground: Color(0xB31C1917),
    ),
    // Portal teal
    CardPalette(
      top: Color(0xFF0D9488),
      bottom: Color(0xFF065F5B),
      foreground: Colors.white,
      mutedForeground: Color(0xD9FFFFFF),
    ),
    // Cosmic plum
    CardPalette(
      top: Color(0xFF6D28D9),
      bottom: Color(0xFF3B0764),
      foreground: Colors.white,
      mutedForeground: Color(0xD9FFFFFF),
    ),
    // Meeseeks sky
    CardPalette(
      top: Color(0xFF38BDF8),
      bottom: Color(0xFF0284C7),
      foreground: Color(0xFF0F172A),
      mutedForeground: Color(0xBF0F172A),
    ),
    // Citadel crimson
    CardPalette(
      top: Color(0xFFE11D48),
      bottom: Color(0xFF881337),
      foreground: Colors.white,
      mutedForeground: Color(0xD9FFFFFF),
    ),
  ];

  /// Deterministically picks a vibrant poster palette for any character ID.
  static CardPalette cardPalette(int id) {
    return cardPalettes[id.abs() % cardPalettes.length];
  }

  static Color statusColor(String status) {
    return switch (status.toLowerCase()) {
      'alive' => aliveGreen,
      'dead' => deadRed,
      _ => unknownAmber,
    };
  }

  static ThemeData get light => _buildTheme(Brightness.light);
  static ThemeData get dark => _buildTheme(Brightness.dark);

  static ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: pickleGreen,
      brightness: brightness,
      primary: isDark ? portalLime : pickleGreen,
      secondary: mortyYellow,
      surface: isDark ? const Color(0xFF0B110E) : const Color(0xFFF4F6F0),
    );

    final fieldColor = isDark ? const Color(0xFF16201B) : Colors.white;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.1)
        : const Color(0xFFDCE3D5);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      fontFamily: fontFamily,
      fontFamilyFallback: fontFamilyFallback,
      scaffoldBackgroundColor: colorScheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: colorScheme.onSurface,
          fontSize: 26,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.8,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: fieldColor,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.8),
        ),
      ),
      chipTheme: ChipThemeData(
        showCheckmark: false,
        backgroundColor: fieldColor,
        selectedColor: isDark ? portalLime : const Color(0xFF111812),
        side: BorderSide(color: borderColor),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        labelStyle: TextStyle(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
        secondaryLabelStyle: TextStyle(
          color: isDark ? const Color(0xFF0B110E) : Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: 13,
        ),
      ),
    );
  }
}
