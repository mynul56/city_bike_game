import '../services/api_service.dart';

class GameRepository {
  final ApiService _api;

  GameRepository(this._api);

  Future<Map<String, dynamic>> startSession(String city) async {
    try {
      return await _api.startGameSession(city);
    } catch (_) {
      // Offline play — return a local session
      return {'sessionId': null};
    }
  }

  Future<void> finishSession({
    required String sessionId,
    required int score,
    required int coins,
    required double distance,
    required double topSpeed,
    required int durationSeconds,
  }) async {
    await _api.finishGameSession(
      sessionId: sessionId,
      score: score,
      coins: coins,
      distance: distance,
      topSpeed: topSpeed,
      durationSeconds: durationSeconds,
    );
  }
}
