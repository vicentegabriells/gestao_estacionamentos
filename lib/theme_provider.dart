import 'package:flutter/material.dart';
import 'package:gestao_estacionamentos/constants/app_colors.dart';

class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode = true;

  bool get isDarkMode => _isDarkMode;

  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  ThemeData getLightTheme() {
    return ThemeData(
      brightness: Brightness.light,
      colorScheme: ColorScheme.light(
        background: AppColors.backgroundLight,
        surface: AppColors.surfaceLight,
        primary: AppColors.primaryLight,
        onBackground: AppColors.textLightLight,
        onSurface: AppColors.textLight,
        onPrimary: AppColors.background,
        secondary: AppColors.adminPrimaryLight,
      ),
      scaffoldBackgroundColor: AppColors.backgroundLight,
    );
  }

  ThemeData getDarkTheme() {
    return ThemeData(
      brightness: Brightness.dark,
      colorScheme: ColorScheme.dark(
        background: AppColors.background,
        surface: AppColors.surface,
        primary: AppColors.primary,
        onBackground: AppColors.textLight,
        onSurface: AppColors.textMuted,
        onPrimary: AppColors.backgroundLight,
        secondary: AppColors.adminPrimary,
      ),
      scaffoldBackgroundColor: AppColors.background,
    );
  }
}