import '../models/user_model.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

class AuthRepository {
  final ApiService _api;
  final StorageService _storage;

  AuthRepository(this._api, this._storage);

  Future<UserModel> register({
    required String username,
    required String email,
    required String password,
  }) async {
    final data = await _api.register(username: username, email: email, password: password);
    await _persistSession(data);
    return UserModel.fromJson(data['user'] as Map<String, dynamic>);
  }

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final data = await _api.login(email: email, password: password);
    await _persistSession(data);
    return UserModel.fromJson(data['user'] as Map<String, dynamic>);
  }

  Future<UserModel> getProfile() async {
    final data = await _api.getProfile();
    return UserModel.fromJson(data['user'] as Map<String, dynamic>);
  }

  Future<void> logout() async {
    await _storage.clearAuthToken();
  }

  Future<bool> isLoggedIn() async {
    final token = await _storage.getAuthToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> _persistSession(Map<String, dynamic> data) async {
    final token = data['token'] as String?;
    final userId = (data['user'] as Map<String, dynamic>?)?['_id'] as String?;
    if (token != null) await _storage.saveAuthToken(token);
    if (userId != null) await _storage.saveUserId(userId);
  }
}
