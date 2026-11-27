import 'package:flutter/material.dart';

class Tk {
  static const double s4 = 4, s8 = 8, s12 = 12, s16 = 16, s24 = 24, s32 = 32;
  static const double r12 = 12, r16 = 16, r20 = 20, r24 = 24, r28 = 28;
  static const Cubic ease = Cubic(0.16, 1, 0.3, 1);
}

class Pal {
  const Pal._({
    required this.dark, required this.bgTop, required this.bgBottom, required this.orbA, required this.orbB,
    required this.glassHi, required this.glassLo, required this.border, required this.text, required this.muted,
    required this.sheet, required this.field, required this.success, required this.warning, required this.danger,
  });
  final bool dark;
  final Color bgTop, bgBottom, orbA, orbB, glassHi, glassLo, border, text, muted, sheet, field, success, warning, danger;

  static const Color btnA = Color(0xFF7A5CFF), btnB = Color(0xFF5B3FE0), silver = Color(0xFFC9CBD6);
  static const LinearGradient btn = LinearGradient(colors: [btnA, btnB], begin: Alignment.topLeft, end: Alignment.bottomRight);

  static const night = Pal._(
    dark: true, bgTop: Color(0xFF120F24), bgBottom: Color(0xFF2A1F5C), orbA: Color(0xFF7C5CFF), orbB: Color(0xFFB9A7FF),
    glassHi: Color(0x2EFFFFFF), glassLo: Color(0x0FFFFFFF), border: Color(0x2EFFFFFF), text: Color(0xFFF5F3FF),
    muted: Color(0xFFB4AED0), sheet: Color(0xFF241B4D), field: Color(0x14FFFFFF),
    success: Color(0xFF34D399), warning: Color(0xFFFBBF24), danger: Color(0xFFFF8A8A),
  );
  static const day = Pal._(
    dark: false, bgTop: Color(0xFFEEEAFE), bgBottom: Color(0xFFD6CCFB), orbA: Color(0xFFA48BFF), orbB: Color(0xFFC9BBFF),
    glassHi: Color(0xB3FFFFFF), glassLo: Color(0x66FFFFFF), border: Color(0xB3FFFFFF), text: Color(0xFF1B1633),
    muted: Color(0xFF4F4870), sheet: Color(0xFFF4F1FF), field: Color(0x80FFFFFF),
    success: Color(0xFF047857), warning: Color(0xFFB45309), danger: Color(0xFFB91C1C),
  );

  static Pal of(BuildContext c) => Theme.of(c).brightness == Brightness.dark ? night : day;
}

const List<IconData> kCatIcons = [
  Icons.directions_bus_rounded, Icons.restaurant_rounded, Icons.home_rounded, Icons.shopping_bag_rounded,
  Icons.favorite_rounded, Icons.school_rounded, Icons.bolt_rounded, Icons.movie_rounded,
  Icons.phone_android_rounded, Icons.pets_rounded, Icons.card_giftcard_rounded, Icons.more_horiz_rounded,
];

ThemeData buildTheme(Brightness b) {
  final p = b == Brightness.dark ? Pal.night : Pal.day;
  final cs = ColorScheme.fromSeed(seedColor: const Color(0xFF7A5CFF), brightness: b)
      .copyWith(primary: p.dark ? const Color(0xFF9B87FF) : const Color(0xFF5B3FE0), onSurface: p.text, surface: p.sheet);
  final base = ThemeData(brightness: b, useMaterial3: true, colorScheme: cs);
  return base.copyWith(
    scaffoldBackgroundColor: Colors.transparent,
    textTheme: base.textTheme.apply(bodyColor: p.text, displayColor: p.text),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: p.sheet,
      contentTextStyle: TextStyle(color: p.text, fontSize: 14),
      actionTextColor: cs.primary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tk.r16)),
    ),
  );
}
