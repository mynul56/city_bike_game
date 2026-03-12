import 'package:equatable/equatable.dart';

abstract class LeaderboardEvent extends Equatable {
  const LeaderboardEvent();
  @override
  List<Object?> get props => [];
}

class LoadGlobalLeaderboardEvent extends LeaderboardEvent {
  const LoadGlobalLeaderboardEvent();
}

class LoadCityLeaderboardEvent extends LeaderboardEvent {
  final String city;
  const LoadCityLeaderboardEvent(this.city);
  @override
  List<Object?> get props => [city];
}

class RefreshLeaderboardEvent extends LeaderboardEvent {
  const RefreshLeaderboardEvent();
}
