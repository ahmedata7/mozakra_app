import 'dart:ui';

import 'package:flutter/material.dart';

class ThemeStyle {
  static final Color primaryColor = Color(0xFF6690E0);
  static final ThemeData lightTheme = ThemeData(
      scaffoldBackgroundColor: Colors.transparent,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        centerTitle: true,
        titleTextStyle: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 30,
            color: Colors.black
        ),
      ),
      colorScheme: ColorScheme.fromSeed(seedColor: Color(0xFF6690E0),
          primary: Color(0xFF6690E0),
          onPrimary: Colors.white,
          secondary: Color(0xFF6690E0),
          onSecondary: Colors.black
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: primaryColor,
        unselectedItemColor: Colors.black,
        selectedIconTheme: IconThemeData(
            size: 32
        ),
      )

  );
}