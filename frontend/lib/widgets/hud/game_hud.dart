import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/game_constants.dart';

/// Full game HUD overlay — NFS style.
/// Shows score/coins top-left, gear + speed top-right, nitro bar bottom-left,
/// and a NEAR MISS popup when triggered.
class GameHud extends StatelessWidget {
  final int score;
  final int coins;
  final String speedFormatted;
  final double nitroLevel; // 0–100
  final int gear; // 1–6
  final bool showNearMiss;
  final int nearMissPoints;
  final int nearMissStreak;
  final VoidCallback onPause;

  const GameHud({
    super.key,
    required this.score,
    required this.coins,
    required this.speedFormatted,
    required this.nitroLevel,
    required this.gear,
    required this.showNearMiss,
    required this.nearMissPoints,
    required this.nearMissStreak,
    required this.onPause,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Stack(
        fit: StackFit.expand,
        children: [
          // ── Top bar ─────────────────────────────────────────────────────
          Positioned(
            top: 8,
            left: 16,
            right: 16,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Score & coins
                _GlassCard(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('SCORE', style: AppTextStyles.labelSmall.copyWith(color: AppColors.textMuted, fontSize: 9)),
                      Text(
                        score.toString().padLeft(7, '0'),
                        style: AppTextStyles.scoreDisplay.copyWith(fontSize: 20),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _GlassCard(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.monetization_on, color: AppColors.gold, size: 16),
                      const SizedBox(width: 4),
                      Text(coins.toString(), style: AppTextStyles.coinDisplay),
                    ],
                  ),
                ),
                const Spacer(),
                // Gear indicator
                _GlassCard(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('GEAR', style: AppTextStyles.labelSmall.copyWith(color: AppColors.textMuted, fontSize: 9)),
                      Text(
                        gear == GameConstants.maxGear ? 'MAX' : 'G$gear',
                        style: AppTextStyles.speedDisplay.copyWith(
                          color: gear == GameConstants.maxGear ? AppColors.primary : AppColors.accent,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          shadows: [
                            Shadow(
                              color: gear == GameConstants.maxGear ? AppColors.primary : AppColors.accent,
                              blurRadius: 10,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Speed
                _GlassCard(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('SPEED', style: AppTextStyles.labelSmall.copyWith(color: AppColors.textMuted, fontSize: 9)),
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
                    child: const Icon(Icons.pause_rounded, color: Colors.white, size: 20),
                  ),
                ),
              ],
            ),
          ),

          // ── Nitro bar (bottom left) ──────────────────────────────────────
          Positioned(
            bottom: 24,
            left: 16,
            right: 16,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _NitroBar(nitroLevel: nitroLevel),
                const Spacer(),
              ],
            ),
          ),

          // ── Near-miss popup (centre) ─────────────────────────────────────
          if (showNearMiss)
            Positioned(
              top: 0,
              bottom: 0,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: Center(
                  child: _NearMissPopup(
                    points: nearMissPoints,
                    streak: nearMissStreak,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Nitro bar ────────────────────────────────────────────────────────────────
class _NitroBar extends StatelessWidget {
  final double nitroLevel;
  const _NitroBar({required this.nitroLevel});

  @override
  Widget build(BuildContext context) {
    final pct = (nitroLevel / GameConstants.nitroMax).clamp(0.0, 1.0);
    final isLow = nitroLevel < 20;
    final barColor = isLow ? AppColors.error : AppColors.accent;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.bolt_rounded, color: barColor, size: 14),
            const SizedBox(width: 3),
            Text('NITRO', style: AppTextStyles.labelSmall.copyWith(color: barColor, fontSize: 10)),
          ],
        ),
        const SizedBox(height: 4),
        Container(
          width: 130,
          height: 10,
          decoration: BoxDecoration(
            color: Colors.black54,
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: Colors.white12),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: AnimatedFractionallySizedBox(
              duration: const Duration(milliseconds: 80),
              widthFactor: pct,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isLow
                        ? [const Color(0xFFFF4444), const Color(0xFFFF8800)]
                        : [const Color(0xFF00BCD4), const Color(0xFF64FFDA)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: barColor.withOpacity(0.7),
                      blurRadius: 6,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Near-miss popup ──────────────────────────────────────────────────────────
class _NearMissPopup extends StatefulWidget {
  final int points;
  final int streak;
  const _NearMissPopup({required this.points, required this.streak});

  @override
  State<_NearMissPopup> createState() => _NearMissPopupState();
}

class _NearMissPopupState extends State<_NearMissPopup> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _fade = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _scale = Tween<double>(begin: 0.6, end: 1.1).animate(CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final comboLabel = widget.streak > 1 ? ' ×${widget.streak} COMBO!' : '';
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Opacity(
        opacity: _fade.value,
        child: Transform.scale(
          scale: _scale.value,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.gold.withOpacity(0.8), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: AppColors.gold.withOpacity(0.4),
                  blurRadius: 24,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'NEAR MISS$comboLabel',
                  style: AppTextStyles.headlineLarge.copyWith(
                    color: AppColors.gold,
                    fontSize: 16,
                    shadows: [
                      const Shadow(color: AppColors.gold, blurRadius: 12),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '+${widget.points} pts',
                  style: AppTextStyles.scoreDisplay.copyWith(
                    color: Colors.white,
                    fontSize: 22,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Shared glass card ────────────────────────────────────────────────────────
class _GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;

  const _GlassCard({
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white10),
      ),
      child: child,
    );
  }
}
