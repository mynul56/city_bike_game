import '../models/leaderboard_entry_model.dart';
import '../services/api_service.dart';

class LeaderboardRepository {
  final ApiService _api;

  LeaderboardRepository(this._api);

  Future<List<LeaderboardEntryModel>> getGlobalLeaderboard() async {
    final raw = await _api.getGlobalLeaderboard();
    return _parse(raw);
  }

  Future<List<LeaderboardEntryModel>> getCityLeaderboard(String city) async {
    final raw = await _api.getCityLeaderboard(city);
    return _parse(raw);
  }

  List<LeaderboardEntryModel> _parse(List<dynamic> raw) {
    return raw
        .asMap()
        .entries
        .map((e) => LeaderboardEntryModel.fromJson({
              ...e.value as Map<String, dynamic>,
              'rank': e.key + 1,
            }))
        .toList();
  }
}
