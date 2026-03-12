/// Stub analytics service.
/// Replace with real Firebase Analytics calls after running `flutterfire configure`.
class AnalyticsService {
  // ── Lifecycle ─────────────────────────────────────────────────────────────

  Future<void> logSessionStart() async {
    // await _analytics.logEvent(name: 'session_start');
  }

  Future<void> logSessionEnd(int durationSeconds) async {
    // await _analytics.logEvent(name: 'session_end', parameters: {'duration': durationSeconds});
  }

  // ── Game events ───────────────────────────────────────────────────────────

  Future<void> logGameStart(String city) async {
    // await _analytics.logEvent(name: 'game_start', parameters: {'city': city});
  }

  Future<void> logGameOver({
    required int score,
    required int coins,
    required double distance,
    required String city,
  }) async {
    // await _analytics.logEvent(name: 'game_over', parameters: {
    //   'score': score, 'coins': coins, 'distance': distance, 'city': city,
    // });
  }

  Future<void> logCitySelected(String city) async {
    // await _analytics.logEvent(name: 'city_selected', parameters: {'city': city});
  }

  Future<void> logAdWatched(String adType) async {
    // await _analytics.logEvent(name: 'ad_watched', parameters: {'type': adType});
  }

  Future<void> setUserId(String userId) async {
    // await _analytics.setUserId(id: userId);
  }
}
