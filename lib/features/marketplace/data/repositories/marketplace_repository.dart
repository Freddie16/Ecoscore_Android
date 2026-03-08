import 'package:dio/dio.dart';
import '../../../../core/api/api_client.dart';
import '../models/marketplace_model.dart';

class MarketplaceRepository {
  final ApiClient _api;
  MarketplaceRepository(this._api);

  Future<List<GreenFund>> getFunds() async {
    try {
      final res = await _api.get('/marketplace/funds');
      final list = res.data['data'] as List<dynamic>;
      return list.map((e) => GreenFund.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) { throw handleDioError(e); }
  }

  Future<List<FundApplication>> getApplications() async {
    try {
      final res = await _api.get('/marketplace/applications');
      final list = res.data['data'] as List<dynamic>;
      return list.map((e) => FundApplication.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) { throw handleDioError(e); }
  }

  Future<void> applyToFund(String fundId) async {
    try {
      await _api.post('/marketplace/apply/$fundId');
    } on DioException catch (e) { throw handleDioError(e); }
  }
}
