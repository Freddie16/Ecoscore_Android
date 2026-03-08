import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:dio/dio.dart';
import '../../../../core/api/api_client.dart';
import '../../../../core/constants/app_constants.dart';
import '../models/user_model.dart';

class AuthRepository {
  final ApiClient _api;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  AuthRepository(this._api);

  // ── Register ─────────────────────────────────────────────────────────────
  Future<UserModel> register({
    required String businessName,
    required String email,
    required String password,
  }) async {
    try {
      final res = await _api.post('/auth/register', data: {
        'businessName': businessName,
        'email': email,
        'password': password,
      });
      final data = res.data['data'] as Map<String, dynamic>;
      final token = data['token'] as String;
      final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
      await _storage.write(key: AppConstants.tokenKey, value: token);
      return user;
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  // ── Login ─────────────────────────────────────────────────────────────────
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final res = await _api.post('/auth/login', data: {
        'email': email,
        'password': password,
      });
      final data = res.data['data'] as Map<String, dynamic>;
      final token = data['token'] as String;
      final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
      await _storage.write(key: AppConstants.tokenKey, value: token);
      return user;
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  // ── Get current user ──────────────────────────────────────────────────────
  Future<UserModel> getMe() async {
    try {
      final res = await _api.get('/auth/me');
      final data = res.data['data'] as Map<String, dynamic>;
      return UserModel.fromJson(data);
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  // ── Logout ────────────────────────────────────────────────────────────────
  Future<void> logout() async {
    await _storage.delete(key: AppConstants.tokenKey);
  }

  // ── Check if token exists ─────────────────────────────────────────────────
  Future<bool> hasToken() async {
    final token = await _storage.read(key: AppConstants.tokenKey);
    return token != null && token.isNotEmpty;
  }

  // ── Update profile ────────────────────────────────────────────────────────
  Future<UserModel> updateProfile(String businessName) async {
    try {
      final res = await _api.patch('/auth/profile', data: {'businessName': businessName});
      return UserModel.fromJson(res.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }
}
