import 'package:flutter/material.dart';

/// پالت: بنفش سلطنتی، آمتیست، طلایی آنتیک، فیروزه‌ای ایرانی، کرم گرم
class C {
  static const purpleDeep = Color(0xFF1B0C38);
  static const purple = Color(0xFF2E1560);
  static const royal = Color(0xFF4A2290);
  static const amethyst = Color(0xFF9B5DE5);
  static const gold = Color(0xFFE9B949);
  static const goldLight = Color(0xFFFFE39A);
  static const goldDark = Color(0xFF9C6B16);
  static const turquoise = Color(0xFF2EC4B6);
  static const sand = Color(0xFFF7EBCB);
  static const ink = Color(0xFF2B1357);
}

const LinearGradient goldGradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [C.goldLight, C.gold, C.goldDark],
);

ThemeData buildTheme() => ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
          seedColor: C.royal, brightness: Brightness.dark),
      scaffoldBackgroundColor: C.purpleDeep,
      snackBarTheme: SnackBarThemeData(
        backgroundColor: C.purple,
        contentTextStyle: const TextStyle(color: C.sand, fontSize: 15),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: C.gold, width: 1.5),
        ),
      ),
    );
