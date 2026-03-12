import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../blocs/leaderboard/leaderboard_bloc.dart';
import '../../blocs/leaderboard/leaderboard_event.dart';
import '../../blocs/leaderboard/leaderboard_state.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/router/app_router.dart';
import '../../widgets/common/leaderboard_tile.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;

  static const _tabs = ['GLOBAL', 'TOKYO', 'DUBAI'];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: _tabs.length, vsync: this);
    _tabCtrl.addListener(_onTabChanged);
    context.read<LeaderboardBloc>().add(const LoadGlobalLeaderboardEvent());
  }

  void _onTabChanged() {
    if (_tabCtrl.indexIsChanging) return;
    final bloc = context.read<LeaderboardBloc>();
    switch (_tabCtrl.index) {
      case 0:
        bloc.add(const LoadGlobalLeaderboardEvent());
      case 1:
        bloc.add(const LoadCityLeaderboardEvent('tokyo'));
      case 2:
        bloc.add(const LoadCityLeaderboardEvent('dubai'));
    }
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => context.canPop() ? context.pop() : context.go(AppRouter.home),
        ),
        title: const Text('LEADERBOARD', style: AppTextStyles.headlineLarge),
        bottom: TabBar(
          controller: _tabCtrl,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textMuted,
          labelStyle: AppTextStyles.labelSmall.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
          tabs: _tabs.map((t) => Tab(text: t)).toList(),
        ),
      ),
      body: BlocBuilder<LeaderboardBloc, LeaderboardState>(
        builder: (context, state) {
          if (state.status == LeaderboardStatus.loading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          if (state.status == LeaderboardStatus.error) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.wifi_off, color: AppColors.textMuted, size: 48),
                  const SizedBox(height: 16),
                  Text(state.error ?? 'Failed to load', style: AppTextStyles.bodyMedium),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () => context.read<LeaderboardBloc>().add(const RefreshLeaderboardEvent()),
                    child: Text('RETRY', style: AppTextStyles.buttonText.copyWith(color: AppColors.primary)),
                  ),
                ],
              ),
            );
          }

          if (state.entries.isEmpty) {
            return const Center(
              child: Text('No entries yet!', style: AppTextStyles.bodyMedium),
            );
          }

          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async => context.read<LeaderboardBloc>().add(const RefreshLeaderboardEvent()),
            child: ListView.builder(
              padding: const EdgeInsets.only(top: 12, bottom: 24),
              itemCount: state.entries.length,
              itemBuilder: (context, i) => LeaderboardTile(entry: state.entries[i]),
            ),
          );
        },
      ),
    );
  }
}
