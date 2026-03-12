import 'dart:io';

import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

import 'storage_service.dart';

class ApiService {
  // Android emulators route 10.0.2.2 to the host machine's loopback.
  // iOS Simulator shares the host network, so localhost works directly.
  static final String _baseUrl = 'http://${Platform.isAndroid ? '10.0.2.2' : 'localhost'}:3000/api';

  final Dio _dio;
  final StorageService _storage;
  final Logger _log = Logger();

  ApiService(this._storage)
      : _dio = Dio(
          BaseOptions(
            baseUrl: _baseUrl,
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 15),
            headers: {'Content-Type': 'application/json'},
          ),
        ) {
    _dio.interceptors.add(_AuthInterceptor(_storage, _log));
    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      logPrint: (o) => _log.d(o.toString()),
    ));
  }

  // ── Auth ─────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
  }) async {
    final res = await _dio.post('/auth/register', data: {
      'username': username,
      'email': email,
      'password': password,
    });
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final res = await _dio.post('/auth/login', data: {
      'email': email,
      'password': password,
    });
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getProfile() async {
    final res = await _dio.get('/auth/profile');
    return res.data as Map<String, dynamic>;
  }

  // ── Game Sessions ─────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> startGameSession(String city) async {
    final res = await _dio.post('/game/start', data: {'city': city});
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> finishGameSession({
    required String sessionId,
    required int score,
    required int coins,
    required double distance,
    required double topSpeed,
    required int durationSeconds,
  }) async {
    final res = await _dio.post('/game/finish', data: {
      'sessionId': sessionId,
      'score': score,
      'coins': coins,
      'distance': distance,
      'topSpeed': topSpeed,
      'durationSeconds': durationSeconds,
    });
    return res.data as Map<String, dynamic>;
  }

  // ── Leaderboard ───────────────────────────────────────────────────────────

  Future<List<dynamic>> getGlobalLeaderboard({int limit = 50}) async {
    final res = await _dio.get('/leaderboard/global', queryParameters: {'limit': limit});
    return res.data['entries'] as List;
  }

  Future<List<dynamic>> getCityLeaderboard(String city, {int limit = 50}) async {
    final res = await _dio.get('/leaderboard/city', queryParameters: {'city': city, 'limit': limit});
    return res.data['entries'] as List;
  }
}

// ── Auth interceptor ─────────────────────────────────────────────────────────

class _AuthInterceptor extends Interceptor {
  final StorageService _storage;
  final Logger _log;

  _AuthInterceptor(this._storage, this._log);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await _storage.getAuthToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _log.e('API error: ${err.response?.statusCode} ${err.message}');
    handler.next(err);
  }
}
