import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppGradients {
  

  //* Splash 
  static const LinearGradient splashGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      AppColors.primaryDark,
      AppColors.primaryMedium,
      Color(0xFF004F53),
    ],
  );

  //* button gradient L to R
  static const LinearGradient primaryButtonGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      AppColors.primary,
      AppColors.primaryMedium,
    ],
  );

  
}
