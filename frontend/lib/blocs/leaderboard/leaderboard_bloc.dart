import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logger/logger.dart';

import '../../repositories/leaderboard_repository.dart';
import 'leaderboard_event.dart';
import 'leaderboard_state.dart';

class LeaderboardBloc extends Bloc<LeaderboardEvent, LeaderboardState> {
  final LeaderboardRepository _leaderboardRepository;
  final Logger _log = Logger();

  LeaderboardBloc(this._leaderboardRepository) : super(const LeaderboardState.initial()) {
    on<LoadGlobalLeaderboardEvent>(_onLoadGlobal);
    on<LoadCityLeaderboardEvent>(_onLoadCity);
    on<RefreshLeaderboardEvent>(_onRefresh);
  }

  Future<void> _onLoadGlobal(
    LoadGlobalLeaderboardEvent event,
    Emitter<LeaderboardState> emit,
  ) async {
    emit(state.copyWith(status: LeaderboardStatus.loading, isGlobal: true));
    try {
      final entries = await _leaderboardRepository.getGlobalLeaderboard();
      emit(state.copyWith(
        status: LeaderboardStatus.loaded,
        entries: entries,
      ));
    } catch (e) {
      _log.e('GlobalLeaderboard error: $e');
      emit(state.copyWith(
        status: LeaderboardStatus.error,
        error: 'Failed to load leaderboard',
      ));
    }
  }

  Future<void> _onLoadCity(
    LoadCityLeaderboardEvent event,
    Emitter<LeaderboardState> emit,
  ) async {
    emit(state.copyWith(
      status: LeaderboardStatus.loading,
      isGlobal: false,
      selectedCity: event.city,
    ));
    try {
      final entries = await _leaderboardRepository.getCityLeaderboard(event.city);
      emit(state.copyWith(
        status: LeaderboardStatus.loaded,
        entries: entries,
      ));
    } catch (e) {
      _log.e('CityLeaderboard error: $e');
      emit(state.copyWith(
        status: LeaderboardStatus.error,
        error: 'Failed to load leaderboard',
      ));
    }
  }

  Future<void> _onRefresh(
    RefreshLeaderboardEvent event,
    Emitter<LeaderboardState> emit,
  ) async {
    if (state.isGlobal) {
      add(const LoadGlobalLeaderboardEvent());
    } else {
      add(LoadCityLeaderboardEvent(state.selectedCity));
    }
  }
}
