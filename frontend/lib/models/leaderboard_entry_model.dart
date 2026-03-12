import 'package:equatable/equatable.dart';

class LeaderboardEntryModel extends Equatable {
  final String userId;
  final String username;
  final String? avatarUrl;
  final int score;
  final int coins;
  final double distance;
  final String city;
  final int rank;
  final DateTime achievedAt;

  const LeaderboardEntryModel({
    required this.userId,
    required this.username,
    this.avatarUrl,
    required this.score,
    required this.coins,
    required this.distance,
    required this.city,
    required this.rank,
    required this.achievedAt,
  });

  factory LeaderboardEntryModel.fromJson(Map<String, dynamic> json) => LeaderboardEntryModel(
        userId: json['userId'] as String,
        username: json['username'] as String,
        avatarUrl: json['avatarUrl'] as String?,
        score: json['score'] as int,
        coins: json['coins'] as int,
        distance: (json['distance'] as num).toDouble(),
        city: json['city'] as String,
        rank: json['rank'] as int? ?? 0,
        achievedAt: DateTime.parse(json['achievedAt'] as String),
      );

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'username': username,
        'avatarUrl': avatarUrl,
        'score': score,
        'coins': coins,
        'distance': distance,
        'city': city,
        'rank': rank,
        'achievedAt': achievedAt.toIso8601String(),
      };

  @override
  List<Object?> get props => [userId, username, score, coins, distance, city, rank, achievedAt];
}
