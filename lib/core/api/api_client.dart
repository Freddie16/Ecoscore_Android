import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/app_constants.dart';

class ApiClient {
  late final Dio _dio;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  ApiClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: const Duration(milliseconds: AppConstants.connectTimeout),
        receiveTimeout: const Duration(milliseconds: AppConstants.receiveTimeout),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    // ── Request interceptor: attach JWT ──────────────────────────────────
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _storage.read(key: AppConstants.tokenKey);
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onResponse: (response, handler) {
          handler.next(response);
        },
        onError: (DioException error, handler) {
          handler.next(error);
        },
      ),
    );
  }

  // ── HTTP helpers ─────────────────────────────────────────────────────────

  Future<Response> get(String path, {Map<String, dynamic>? queryParameters}) =>
      _dio.get(path, queryParameters: queryParameters);

  Future<Response> post(String path, {dynamic data}) =>
      _dio.post(path, data: data);

  Future<Response> patch(String path, {dynamic data}) =>
      _dio.patch(path, data: data);

  Future<Response> delete(String path) => _dio.delete(path);

  Future<Response> postFormData(String path, FormData formData) =>
      _dio.post(path, data: formData);
}

/// Extracts the `data` field from a standard API response.
/// Backend always returns: { success: true, data: <payload> }
T parseData<T>(Response response, T Function(dynamic json) fromJson) {
  final body = response.data as Map<String, dynamic>;
  return fromJson(body['data']);
}

List<T> parseList<T>(Response response, T Function(Map<String, dynamic>) fromJson) {
  final body = response.data as Map<String, dynamic>;
  final list = body['data'] as List<dynamic>;
  return list.map((e) => fromJson(e as Map<String, dynamic>)).toList();
}

/// Converts DioException to a user-friendly message.
String handleDioError(DioException e) {
  if (e.response != null) {
    final data = e.response!.data;
    if (data is Map && data['message'] != null) {
      return data['message'] as String;
    }
    return 'Server error (${e.response!.statusCode})';
  }
  if (e.type == DioExceptionType.connectionTimeout ||
      e.type == DioExceptionType.receiveTimeout) {
    return 'Connection timed out. The server may be waking up — try again in 30 seconds.';
  }
  if (e.type == DioExceptionType.connectionError) {
    return 'No internet connection.';
  }
  return e.message ?? 'Something went wrong.';
}
