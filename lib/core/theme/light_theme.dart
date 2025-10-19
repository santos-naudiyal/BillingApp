import 'package:billingapp/core/constants/app_color.dart';
import 'package:flutter/material.dart';
import '../constants/app_text_styles.dart';

final ThemeData lightThemeData = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    brightness: Brightness.light,
    background: AppColors.textPrimary,
  ),
  textTheme: TextTheme(
    headlineMedium: AppTextStyles.headline1,
    bodyMedium: AppTextStyles.bodyText1,
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      foregroundColor: Colors.white,
      backgroundColor: AppColors.primary,
      textStyle: AppTextStyles.button,
    ),
  ),
  cardTheme: CardThemeData( // Changed from CardTheme to CardThemeData
    elevation: 4,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    color: Colors.white, // Added for explicit card color in light theme
  ),
);