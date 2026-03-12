import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _tokenKey = 'auth_token';
  static const String _userIdKey = 'user_id';
  static const String _highScoreKey = 'high_score';
  static const String _totalCoinsKey = 'total_coins';
  static const String _sfxEnabledKey = 'sfx_enabled';
  static const String _musicEnabledKey = 'music_enabled';
  static const String _selectedCityKey = 'selected_city';
  static const String _onboardingDoneKey = 'onboarding_done';

  final FlutterSecureStorage _secure;
  final SharedPreferences _prefs;

  StorageService(this._prefs)
      : _secure = const FlutterSecureStorage(
          aOptions: AndroidOptions(encryptedSharedPreferences: true),
        );

  // ── Secure storage ────────────────────────────────────────────────────────

  Future<void> saveAuthToken(String token) => _secure.write(key: _tokenKey, value: token);

  Future<String?> getAuthToken() => _secure.read(key: _tokenKey);

  Future<void> clearAuthToken() => _secure.delete(key: _tokenKey);

  Future<void> saveUserId(String userId) => _secure.write(key: _userIdKey, value: userId);

  Future<String?> getUserId() => _secure.read(key: _userIdKey);

  Future<void> clearAll() => _secure.deleteAll();

  // ── Prefs ─────────────────────────────────────────────────────────────────

  int get highScore => _prefs.getInt(_highScoreKey) ?? 0;
  Future<void> saveHighScore(int score) => _prefs.setInt(_highScoreKey, score);

  int get totalCoins => _prefs.getInt(_totalCoinsKey) ?? 0;
  Future<void> saveTotalCoins(int coins) => _prefs.setInt(_totalCoinsKey, coins);

  bool get sfxEnabled => _prefs.getBool(_sfxEnabledKey) ?? true;
  Future<void> setSfxEnabled(bool value) => _prefs.setBool(_sfxEnabledKey, value);

  bool get musicEnabled => _prefs.getBool(_musicEnabledKey) ?? true;
  Future<void> setMusicEnabled(bool value) => _prefs.setBool(_musicEnabledKey, value);

  String get selectedCity => _prefs.getString(_selectedCityKey) ?? 'tokyo';
  Future<void> saveSelectedCity(String city) => _prefs.setString(_selectedCityKey, city);

  bool get onboardingDone => _prefs.getBool(_onboardingDoneKey) ?? false;
  Future<void> setOnboardingDone() => _prefs.setBool(_onboardingDoneKey, true);
}
