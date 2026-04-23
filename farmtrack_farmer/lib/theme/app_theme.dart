import 'package:flutter/material.dart';

class AppTheme {
  static const green600 = Color(0xFF3B6D11);
  static const green400 = Color(0xFF639922);
  static const green200 = Color(0xFF97C459);
  static const green50  = Color(0xFFEAF3DE);
  static const teal400  = Color(0xFF1D9E75);
  static const amber400 = Color(0xFFEF9F27);
  static const amber50  = Color(0xFFFAEEDA);
  static const amber600 = Color(0xFFBA7517);
  static const coral400 = Color(0xFFD85A30);
  static const coral50  = Color(0xFFFAECE7);
  static const coral600 = Color(0xFF993C1D);
  static const blue400  = Color(0xFF378ADD);
  static const blue50   = Color(0xFFE6F1FB);
  static const bg       = Color(0xFFF7F6F2);
  static const surface  = Color(0xFFFFFFFF);
  static const border   = Color(0xFFE8E6E0);
  static const text1    = Color(0xFF1A1A18);
  static const text2    = Color(0xFF5F5E5A);
  static const text3    = Color(0xFF888780);
  static const gray50   = Color(0xFFF1EFE8);

  static final light = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: green600, primary: green600, surface: surface),
    scaffoldBackgroundColor: bg,
    appBarTheme: const AppBarTheme(
      backgroundColor: surface,
      foregroundColor: text1,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      titleTextStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: text1),
    ),
    cardTheme: CardThemeData(
      color: surface, elevation: 0, margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: border),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true, fillColor: surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      labelStyle: const TextStyle(fontSize: 13, color: text2),
      hintStyle: const TextStyle(fontSize: 13, color: text3),
      prefixIconColor: text3,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: border)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: border)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: green400, width: 1.8)),
      errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: coral400)),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: green600, foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 0,
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: green600,
        side: const BorderSide(color: border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: green600),
    ),
    dividerTheme: const DividerThemeData(color: border, space: 1),
  );
}
