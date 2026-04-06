import 'package:flutter/material.dart';

class AppTheme {
  // 🎨 Palet warna utama
  static const Color red = Color(0xFFCC1F1F); // warna lama tetap!
  static const Color primary = Color(0xFFB71C1C);
  static const Color secondary = Color(0xFFFF9800);
  static const Color chip = Color(0xFFE5E5E5);
  static const Color textDark = Colors.white; // ← UBAH TEKS JADI PUTIH
  static const Color textLight = Colors.white;
  static const Color success = Color(0xFF4CAF50);
  static const Color danger = Color(0xFFF44336);

  // 🎨 ThemeData global
  static ThemeData theme = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: red,
    fontFamily: 'Oxygen',

    appBarTheme: const AppBarTheme(
      backgroundColor: red,
      foregroundColor: Colors.white,  // ← teks AppBar putih
      elevation: 0,
      centerTitle: true,
      iconTheme: IconThemeData(color: Colors.white), // ← icon appbar putih
    ),

    textTheme: const TextTheme().apply(
      bodyColor: Colors.white,     // ← semua teks jadi putih
      displayColor: Colors.white,  // ← judul-judul jadi putih
    ),

    colorScheme: ColorScheme.fromSwatch().copyWith(
      primary: primary,
      secondary: secondary,
    ),
  );

  // 🖋️ Style teks standar
  static TextStyle title(double size) => TextStyle(
        fontFamily: 'Staatliches',
        fontSize: size,
        height: 1.1,
        color: Colors.white, // ← judul putih
      );

  static TextStyle body([
    double size = 14,
    FontWeight w = FontWeight.w400,
    Color c = Colors.white, // ← teks putih
  ]) =>
      TextStyle(
        fontFamily: 'Oxygen',
        fontSize: size,
        fontWeight: w,
        color: c,
      );

  static TextStyle chipText([
    double size = 12,
    FontWeight w = FontWeight.w500,
  ]) =>
      TextStyle(
        fontFamily: 'Oxygen',
        fontSize: size,
        fontWeight: w,
        color: Colors.black, // chip tetap hitam agar terbaca
      );
}
