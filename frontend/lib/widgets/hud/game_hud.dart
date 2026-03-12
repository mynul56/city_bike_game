import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';

/// Full game HUD overlay shown on top of the Flame GameWidget.
class GameHud extends StatelessWidget {
  final int score;
  final int coins;
  final String speedFormatted;
  final VoidCallback onPause;

  const GameHud({
    super.key,
    required this.score,
    required this.coins,
    required this.speedFormatted,
    required this.onPause,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Score
            _GlassCard(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('SCORE', style: AppTextStyles.labelSmall.copyWith(color: AppColors.textMuted)),
                  Text(
                    score.toString().padLeft(6, '0'),
                    style: AppTextStyles.scoreDisplay.copyWith(fontSize: 22),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            // Coins
            _GlassCard(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.monetization_on, color: AppColors.gold, size: 18),
                  const SizedBox(width: 4),
                  Text(coins.toString(), style: AppTextStyles.coinDisplay),
                ],
              ),
            ),

            const Spacer(),

            // Speed
            _GlassCard(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('SPEED', style: AppTextStyles.labelSmall.copyWith(color: AppColors.textMuted)),
                  Text(speedFormatted, style: AppTextStyles.speedDisplay),
                ],
              ),
            ),

            const SizedBox(width: 8),

            // Pause
            GestureDetector(
              onTap: onPause,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black45,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white10),
                ),
                padding: const EdgeInsets.all(10),
                child: const Icon(Icons.pause_rounded, color: Colors.white, size: 22),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlassCard extends StatelessWidget {
  final Widget child;
  const _GlassCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white10),
      ),
      child: child,
    );
  }
}
