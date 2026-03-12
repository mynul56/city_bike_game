import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Typography system using Orbitron and Russo One fonts.
class AppTextStyles {
  AppTextStyles._();

  static const String _orbitron = 'Orbitron';
  static const String _russo = 'RussoOne';

  static const TextStyle displayLarge = TextStyle(
    fontFamily: _orbitron,
    fontSize: 36,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: 2.0,
  );

  static const TextStyle displayMedium = TextStyle(
    fontFamily: _orbitron,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: 1.5,
  );

  static const TextStyle headlineLarge = TextStyle(
    fontFamily: _russo,
    fontSize: 24,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    letterSpacing: 1.0,
  );

  static const TextStyle headlineMedium = TextStyle(
    fontFamily: _russo,
    fontSize: 20,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontFamily: _russo,
    fontSize: 16,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontFamily: _russo,
    fontSize: 14,
    color: AppColors.textSecondary,
  );

  static const TextStyle scoreDisplay = TextStyle(
    fontFamily: _orbitron,
    fontSize: 32,
    fontWeight: FontWeight.w700,
    color: AppColors.primary,
    letterSpacing: 3.0,
    shadows: [Shadow(color: AppColors.primary, blurRadius: 12)],
  );

  static const TextStyle coinDisplay = TextStyle(
    fontFamily: _orbitron,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.gold,
    shadows: [Shadow(color: AppColors.gold, blurRadius: 8)],
  );

  static const TextStyle speedDisplay = TextStyle(
    fontFamily: _orbitron,
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: AppColors.accent,
    shadows: [Shadow(color: AppColors.accent, blurRadius: 6)],
  );

  static const TextStyle buttonText = TextStyle(
    fontFamily: _orbitron,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: 2.0,
  );

  static const TextStyle labelSmall = TextStyle(
    fontFamily: _russo,
    fontSize: 12,
    color: AppColors.textMuted,
    letterSpacing: 1.2,
  );
}
