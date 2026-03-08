import 'package:dio/dio.dart';
import '../../../../core/api/api_client.dart';
import '../models/carbon_model.dart';

class CarbonRepository {
  final ApiClient _api;
  CarbonRepository(this._api);

  Future<CarbonSummary> getAll() async {
    try {
      final res = await _api.get('/carbon');
      return CarbonSummary.fromJson(res.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) { throw handleDioError(e); }
  }

  Future<CarbonCredit> create(Map<String, dynamic> data) async {
    try {
      final res = await _api.post('/carbon', data: data);
      return CarbonCredit.fromJson(res.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) { throw handleDioError(e); }
  }

  Future<CarbonCredit> verify(String id) async {
    try {
      final res = await _api.patch('/carbon/$id/verify');
      return CarbonCredit.fromJson(res.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) { throw handleDioError(e); }
  }

  Future<CarbonCredit> list(String id) async {
    try {
      final res = await _api.patch('/carbon/$id/list');
      return CarbonCredit.fromJson(res.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) { throw handleDioError(e); }
  }

  Future<CarbonCredit> sell(String id) async {
    try {
      final res = await _api.patch('/carbon/$id/sell');
      return CarbonCredit.fromJson(res.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) { throw handleDioError(e); }
  }
}
