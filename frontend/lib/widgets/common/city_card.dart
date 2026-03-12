import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';

class CityCard extends StatelessWidget {
  final String cityId;
  final String cityName;
  final String tagline;
  final List<Color> gradientColors;
  final bool isSelected;
  final VoidCallback onTap;

  const CityCard({
    super.key,
    required this.cityId,
    required this.cityName,
    required this.tagline,
    required this.gradientColors,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        height: 180,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradientColors,
          ),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.transparent,
            width: 2.5,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: gradientColors.last.withOpacity(0.5),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  )
                ]
              : [],
        ),
        child: Stack(
          children: [
            // City illustration placeholder
            Positioned(
              right: 12,
              bottom: 12,
              child: Opacity(
                opacity: 0.15,
                child: Icon(
                  cityId == 'tokyo' ? Icons.location_city : Icons.account_balance,
                  size: 100,
                  color: Colors.white,
                ),
              ),
            ),

            // Content
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isSelected)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text('SELECTED',
                          style: AppTextStyles.labelSmall.copyWith(
                              color: Colors.white, fontSize: 10)),
                    ),
                  const Spacer(),
                  Text(cityName, style: AppTextStyles.displayMedium),
                  const SizedBox(height: 4),
                  Text(tagline,
                      style: AppTextStyles.bodyMedium
                          .copyWith(color: Colors.white70)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
