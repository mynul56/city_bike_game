import 'package:equatable/equatable.dart';

import '../../models/leaderboard_entry_model.dart';

enum LeaderboardStatus { initial, loading, loaded, error }

class LeaderboardState extends Equatable {
  final LeaderboardStatus status;
  final List<LeaderboardEntryModel> entries;
  final String selectedCity;
  final bool isGlobal;
  final String? error;

  const LeaderboardState({
    this.status = LeaderboardStatus.initial,
    this.entries = const [],
    this.selectedCity = 'tokyo',
    this.isGlobal = true,
    this.error,
  });

  const LeaderboardState.initial() : this();

  LeaderboardState copyWith({
    LeaderboardStatus? status,
    List<LeaderboardEntryModel>? entries,
    String? selectedCity,
    bool? isGlobal,
    String? error,
  }) =>
      LeaderboardState(
        status: status ?? this.status,
        entries: entries ?? this.entries,
        selectedCity: selectedCity ?? this.selectedCity,
        isGlobal: isGlobal ?? this.isGlobal,
        error: error ?? this.error,
      );

  @override
  List<Object?> get props => [status, entries, selectedCity, isGlobal, error];
}
