import 'package:flutter/material.dart';
import 'app_colors.dart';

abstract final class AppTheme {
  static ThemeData get light {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primaryGreen),
      scaffoldBackgroundColor: AppColors.lightBackground,
      fontFamily: 'Arial',
      useMaterial3: true,
    );
  }
}
