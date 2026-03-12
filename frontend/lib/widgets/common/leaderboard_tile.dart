import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../models/leaderboard_entry_model.dart';

class LeaderboardTile extends StatelessWidget {
  final LeaderboardEntryModel entry;

  const LeaderboardTile({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final isTopThree = entry.rank <= 3;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isTopThree
            ? AppColors.cardBg.withOpacity(0.95)
            : AppColors.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isTopThree ? _rankColor(entry.rank) : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          // Rank
          SizedBox(
            width: 36,
            child: Text(
              _rankLabel(entry.rank),
              style: AppTextStyles.headlineMedium.copyWith(
                color: _rankColor(entry.rank),
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 12),

          // Avatar placeholder
          CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.surface,
            child: Text(
              entry.username.isNotEmpty ? entry.username[0].toUpperCase() : '?',
              style: AppTextStyles.bodyLarge,
            ),
          ),
          const SizedBox(width: 12),

          // Name & city
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.username, style: AppTextStyles.bodyLarge),
                Text(
                  entry.city.toUpperCase(),
                  style: AppTextStyles.labelSmall,
                ),
              ],
            ),
          ),

          // Score
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                entry.score.toString(),
                style: AppTextStyles.scoreDisplay.copyWith(fontSize: 18),
              ),
              Row(
                children: [
                  const Icon(Icons.monetization_on,
                      color: AppColors.gold, size: 12),
                  const SizedBox(width: 2),
                  Text(entry.coins.toString(),
                      style: AppTextStyles.labelSmall
                          .copyWith(color: AppColors.gold)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _rankColor(int rank) {
    switch (rank) {
      case 1:
        return const Color(0xFFFFD700);
      case 2:
        return const Color(0xFFC0C0C0);
      case 3:
        return const Color(0xFFCD7F32);
      default:
        return AppColors.textMuted;
    }
  }

  String _rankLabel(int rank) {
    if (rank <= 3) return ['🥇', '🥈', '🥉'][rank - 1];
    return '#$rank';
  }
}
