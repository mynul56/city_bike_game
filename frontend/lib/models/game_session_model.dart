import 'package:equatable/equatable.dart';

class GameSessionModel extends Equatable {
  final String? id;
  final String userId;
  final String city;
  final int score;
  final int coins;
  final double distance;
  final double topSpeed;
  final int durationSeconds;
  final DateTime playedAt;

  const GameSessionModel({
    this.id,
    required this.userId,
    required this.city,
    required this.score,
    required this.coins,
    required this.distance,
    required this.topSpeed,
    required this.durationSeconds,
    required this.playedAt,
  });

  factory GameSessionModel.fromJson(Map<String, dynamic> json) => GameSessionModel(
        id: json['_id'] as String?,
        userId: json['userId'] as String,
        city: json['city'] as String,
        score: json['score'] as int,
        coins: json['coins'] as int,
        distance: (json['distance'] as num).toDouble(),
        topSpeed: (json['topSpeed'] as num).toDouble(),
        durationSeconds: json['durationSeconds'] as int,
        playedAt: DateTime.parse(json['playedAt'] as String),
      );

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'city': city,
        'score': score,
        'coins': coins,
        'distance': distance,
        'topSpeed': topSpeed,
        'durationSeconds': durationSeconds,
        'playedAt': playedAt.toIso8601String(),
      };

  @override
  List<Object?> get props => [id, userId, city, score, coins, distance, topSpeed, durationSeconds, playedAt];
}
