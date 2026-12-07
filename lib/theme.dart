import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Prototipteki renkler.
class HuzurColors {
  static const ground = Color(0xFFF4F2EC);
  static const ink = Color(0xFF1C2B26);
  static const muted = Color(0xFF55645E);
  static const accent = Color(0xFF1F5C4A);
  static const accentSoft = Color(0xFFE4EFEA);
  static const gold = Color(0xFF8A6418);
  static const goldBar = Color(0xFFE9C46A);
  static const line = Color(0xFFE2DED3);
  static const card = Colors.white;
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: HuzurColors.accent,
      primary: HuzurColors.accent,
      surface: HuzurColors.ground,
    ),
    scaffoldBackgroundColor: HuzurColors.ground,
  );
  return base.copyWith(
    textTheme: GoogleFonts.interTextTheme(base.textTheme).apply(
      bodyColor: HuzurColors.ink,
      displayColor: HuzurColors.ink,
    ),
    cardTheme: const CardTheme(
      color: HuzurColors.card,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
        side: BorderSide(color: HuzurColors.line),
      ),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: HuzurColors.accentSoft,
    ),
  );
}

TextStyle arabicStyle(double size) =>
    GoogleFonts.amiri(fontSize: size, height: 1.7, color: HuzurColors.ink);

const sectionLabel = TextStyle(
  fontSize: 12,
  fontWeight: FontWeight.w600,
  letterSpacing: 0.8,
  color: HuzurColors.gold,
);
