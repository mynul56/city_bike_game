import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/router/app_router.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/buttons/secondary_button.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF0A0A0A), Color(0xFF1A0520)],
              ),
            ),
          ),

          // Neon glow accent
          Positioned(
            top: -80,
            left: -80,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withOpacity(0.08),
              ),
            ),
          ),

          // Main content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const Spacer(flex: 2),

                  // Logo
                  const Icon(Icons.two_wheeler, color: AppColors.primary, size: 72),
                  const SizedBox(height: 16),
                  Text('CITY', style: AppTextStyles.displayLarge),
                  Text(
                    'BIKE RACE',
                    style: AppTextStyles.displayLarge.copyWith(
                      color: AppColors.primary,
                      shadows: const [
                        Shadow(color: AppColors.primary, blurRadius: 24),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Ride through the city. Dodge traffic. Survive.',
                    style: AppTextStyles.bodyMedium,
                    textAlign: TextAlign.center,
                  ),

                  const Spacer(flex: 3),

                  // Play button
                  PrimaryButton(
                    label: 'PLAY',
                    icon: Icons.play_arrow_rounded,
                    onPressed: () => context.push(AppRouter.citySelection),
                  ),
                  const SizedBox(height: 14),

                  SecondaryButton(
                    label: 'LEADERBOARD',
                    icon: Icons.leaderboard_rounded,
                    onPressed: () => context.push(AppRouter.leaderboard),
                  ),
                  const SizedBox(height: 14),

                  SecondaryButton(
                    label: 'SETTINGS',
                    icon: Icons.settings_rounded,
                    onPressed: () => context.push(AppRouter.settings),
                  ),

                  const Spacer(),

                  Text('v1.0.0', style: AppTextStyles.labelSmall),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
