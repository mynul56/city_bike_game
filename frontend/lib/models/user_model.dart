import 'package:equatable/equatable.dart';

class UserModel extends Equatable {
  final String id;
  final String username;
  final String email;
  final int totalCoins;
  final int highScore;
  final String? avatarUrl;
  final DateTime createdAt;

  const UserModel({
    required this.id,
    required this.username,
    required this.email,
    this.totalCoins = 0,
    this.highScore = 0,
    this.avatarUrl,
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['_id'] as String? ?? json['id'] as String,
        username: json['username'] as String,
        email: json['email'] as String,
        totalCoins: json['totalCoins'] as int? ?? 0,
        highScore: json['highScore'] as int? ?? 0,
        avatarUrl: json['avatarUrl'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'email': email,
        'totalCoins': totalCoins,
        'highScore': highScore,
        'avatarUrl': avatarUrl,
        'createdAt': createdAt.toIso8601String(),
      };

  UserModel copyWith({
    String? id,
    String? username,
    String? email,
    int? totalCoins,
    int? highScore,
    String? avatarUrl,
    DateTime? createdAt,
  }) =>
      UserModel(
        id: id ?? this.id,
        username: username ?? this.username,
        email: email ?? this.email,
        totalCoins: totalCoins ?? this.totalCoins,
        highScore: highScore ?? this.highScore,
        avatarUrl: avatarUrl ?? this.avatarUrl,
        createdAt: createdAt ?? this.createdAt,
      );

  @override
  List<Object?> get props => [id, username, email, totalCoins, highScore, avatarUrl, createdAt];
}
