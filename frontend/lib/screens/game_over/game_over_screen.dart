import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/router/app_router.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/buttons/secondary_button.dart';

class GameOverScreen extends StatefulWidget {
  final int score;
  final int coins;
  final double distance;
  final String city;

  const GameOverScreen({
    super.key,
    required this.score,
    required this.coins,
    required this.distance,
    required this.city,
  });

  @override
  State<GameOverScreen> createState() => _GameOverScreenState();
}

class _GameOverScreenState extends State<GameOverScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
      parent: _ctrl,
      curve: Curves.easeOut,
    ));
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  String get _distanceFormatted => widget.distance >= 1000
      ? '${(widget.distance / 1000).toStringAsFixed(2)} km'
      : '${widget.distance.toStringAsFixed(0)} m';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: SlideTransition(
          position: _slideAnim,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const Spacer(),

                  // Title
                  const Icon(Icons.warning_amber_rounded, color: AppColors.primary, size: 64),
                  const SizedBox(height: 12),
                  Text('GAME OVER',
                      style: AppTextStyles.displayLarge.copyWith(
                        color: AppColors.primary,
                        shadows: const [
                          Shadow(color: AppColors.primary, blurRadius: 20),
                        ],
                      )),

                  const SizedBox(height: 36),

                  // Stats card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.cardBg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: Column(
                      children: [
                        _StatRow(
                          label: 'SCORE',
                          value: widget.score.toString().padLeft(6, '0'),
                          valueStyle: AppTextStyles.scoreDisplay,
                        ),
                        const Divider(color: Colors.white10, height: 28),
                        _StatRow(
                          label: 'COINS',
                          value: '+${widget.coins}',
                          valueStyle: AppTextStyles.coinDisplay,
                          icon: Icons.monetization_on,
                          iconColor: AppColors.gold,
                        ),
                        const SizedBox(height: 12),
                        _StatRow(
                          label: 'DISTANCE',
                          value: _distanceFormatted,
                          valueStyle: AppTextStyles.bodyLarge.copyWith(color: AppColors.accent),
                        ),
                        const SizedBox(height: 12),
                        _StatRow(
                          label: 'CITY',
                          value: widget.city.toUpperCase(),
                          valueStyle: AppTextStyles.bodyLarge,
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),

                  PrimaryButton(
                    label: 'PLAY AGAIN',
                    icon: Icons.refresh_rounded,
                    onPressed: () => context.pushReplacement(
                      AppRouter.game,
                      extra: {'city': widget.city},
                    ),
                  ),
                  const SizedBox(height: 14),

                  SecondaryButton(
                    label: 'LEADERBOARD',
                    icon: Icons.leaderboard_rounded,
                    onPressed: () => context.go(AppRouter.leaderboard),
                  ),
                  const SizedBox(height: 14),

                  TextButton(
                    onPressed: () => context.go(AppRouter.home),
                    child: Text('HOME', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted)),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final String value;
  final TextStyle valueStyle;
  final IconData? icon;
  final Color? iconColor;

  const _StatRow({
    required this.label,
    required this.value,
    required this.valueStyle,
    this.icon,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.labelSmall),
        Row(
          children: [
            if (icon != null) ...[
              Icon(icon, color: iconColor, size: 16),
              const SizedBox(width: 4),
            ],
            Text(value, style: valueStyle),
          ],
        ),
      ],
    );
  }
}
