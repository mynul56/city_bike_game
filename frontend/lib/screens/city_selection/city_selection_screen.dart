import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/router/app_router.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/common/city_card.dart';

class CitySelectionScreen extends StatefulWidget {
  const CitySelectionScreen({super.key});

  @override
  State<CitySelectionScreen> createState() => _CitySelectionScreenState();
}

class _CitySelectionScreenState extends State<CitySelectionScreen> {
  String _selectedCity = 'tokyo';

  static const _cities = [
    _CityData(
      id: 'tokyo',
      name: 'TOKYO',
      tagline: 'Neon nights • Rain-slicked streets • Night racing',
      gradientColors: [Color(0xFF050510), Color(0xFF0D0D40), Color(0xFF200040)],
    ),
    _CityData(
      id: 'dubai',
      name: 'DUBAI',
      tagline: 'Desert heat • Sunset skies • Wide highways',
      gradientColors: [Color(0xFFFF8C42), Color(0xFFFF6B35), Color(0xFF7B3F00)],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        title: Text('SELECT CITY', style: AppTextStyles.headlineLarge),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Choose your racing environment',
              style: AppTextStyles.bodyMedium,
            ),
          ),
          const SizedBox(height: 16),

          // City cards
          Expanded(
            child: ListView.builder(
              itemCount: _cities.length,
              itemBuilder: (context, i) {
                final city = _cities[i];
                return CityCard(
                  cityId: city.id,
                  cityName: city.name,
                  tagline: city.tagline,
                  gradientColors: city.gradientColors,
                  isSelected: _selectedCity == city.id,
                  onTap: () => setState(() => _selectedCity = city.id),
                );
              },
            ),
          ),

          // CTA
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            child: PrimaryButton(
              label: 'START RACE',
              icon: Icons.flag_rounded,
              onPressed: () => context.push(
                AppRouter.game,
                extra: {'city': _selectedCity},
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CityData {
  final String id;
  final String name;
  final String tagline;
  final List<Color> gradientColors;

  const _CityData({
    required this.id,
    required this.name,
    required this.tagline,
    required this.gradientColors,
  });
}
