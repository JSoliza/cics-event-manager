import 'package:flutter/material.dart';

import 'constants.dart';

class AppTheme {
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,

    scaffoldBackgroundColor: AppConstants.backgroundColor,

    colorScheme: ColorScheme.fromSeed(seedColor: AppConstants.primaryColor),

    appBarTheme: const AppBarTheme(
      centerTitle: true,

      elevation: 0,

      backgroundColor: AppConstants.primaryColor,

      foregroundColor: Colors.white,
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppConstants.primaryColor,

        foregroundColor: Colors.white,

        minimumSize: const Size(double.infinity, 50),

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        ),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,

      fillColor: Colors.white,

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
      ),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),

        borderSide: const BorderSide(color: Colors.grey),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),

        borderSide: const BorderSide(
          color: AppConstants.primaryColor,

          width: 2,
        ),
      ),
    ),

    cardTheme: CardThemeData(
      color: AppConstants.cardColor,

      elevation: 3,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
      ),
    ),

    textTheme: const TextTheme(
      headlineLarge: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),

      headlineMedium: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),

      bodyLarge: TextStyle(fontSize: 16),
    ),
  );
}
