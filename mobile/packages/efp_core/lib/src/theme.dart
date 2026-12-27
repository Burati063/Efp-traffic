import 'package:flutter/material.dart';

/// Ethiopian Federal Police visual identity: deep police navy with the
/// Ethiopian green–yellow–red tricolour as the brand accent.
class EfpColors {
  static const navy = Color(0xFF12284C);
  static const navyDark = Color(0xFF0B1A33);
  static const navyMid = Color(0xFF1F427F);
  static const navySoft = Color(0xFFEEF4FB);
  static const green = Color(0xFF078930);
  static const yellow = Color(0xFFFCDD09);
  static const red = Color(0xFFDA121A);
  static const gold = Color(0xFFF59E0B);
  static const goldSoft = Color(0xFFFEF3C7);
  static const surface = Color(0xFFF4F6FA);
  static const ink = Color(0xFF0F172A);
  static const muted = Color(0xFF64748B);
  static const border = Color(0xFFE2E8F0);
  static const success = Color(0xFF059669);
  static const successSoft = Color(0xFFECFDF5);
  static const warning = Color(0xFFD97706);
  static const warningSoft = Color(0xFFFFFBEB);
  static const danger = Color(0xFFDC2626);
  static const dangerSoft = Color(0xFFFEF2F2);

  /// Ethiopian flag tricolour: green → yellow → red.
  static const brandGradient = LinearGradient(
    colors: [green, Color(0xFFD4A400), red],
    stops: [0.0, 0.55, 1.0],
  );

  static const greenGoldGradient = LinearGradient(
    colors: [green, Color(0xFF0E9F4B), Color(0xFFD4A400)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const navyGradient = LinearGradient(
    colors: [navyDark, navy, Color(0xFF0D3B2F)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const navyGreenGradient = LinearGradient(
    colors: [Color(0xFF12284C), Color(0xFF0D3B2F), green],
    stops: [0.0, 0.62, 1.0],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class EfpTheme {
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: EfpColors.navy,
      brightness: Brightness.light,
    ).copyWith(
      primary: EfpColors.navy,
      onPrimary: Colors.white,
      secondary: EfpColors.gold,
      onSecondary: EfpColors.navyDark,
      surface: Colors.white,
      onSurface: EfpColors.ink,
      error: EfpColors.danger,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: EfpColors.surface,
      visualDensity: VisualDensity.standard,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: EfpColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: EfpColors.ink,
          fontSize: 19,
          fontWeight: FontWeight.w700,
        ),
      ),
      textTheme: const TextTheme(
        headlineSmall: TextStyle(fontWeight: FontWeight.w800, color: EfpColors.ink, letterSpacing: -0.4),
        titleLarge: TextStyle(fontWeight: FontWeight.w700, color: EfpColors.ink),
        titleMedium: TextStyle(fontWeight: FontWeight.w700, color: EfpColors.ink),
        bodyLarge: TextStyle(color: EfpColors.ink, height: 1.4),
        bodyMedium: TextStyle(color: EfpColors.ink, height: 1.4),
        bodySmall: TextStyle(color: EfpColors.muted, height: 1.35),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
        labelStyle: const TextStyle(color: EfpColors.muted),
        hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
        prefixIconColor: EfpColors.muted,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: EfpColors.navy, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: EfpColors.danger),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: EfpColors.navy,
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFF94A3B8),
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: EfpColors.navy,
          minimumSize: const Size.fromHeight(50),
          side: const BorderSide(color: Color(0xFFCBD5E1)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: EfpColors.navy,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        side: const BorderSide(color: EfpColors.border),
      ),
      dividerTheme: const DividerThemeData(color: EfpColors.border, thickness: 1, space: 1),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: EfpColors.navyDark,
        contentTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        indicatorColor: EfpColors.navySoft,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 11.5,
            fontWeight: states.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
            color: states.contains(WidgetState.selected) ? EfpColors.navy : EfpColors.muted,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? EfpColors.navy : EfpColors.muted,
          ),
        ),
      ),
    );
  }
}
