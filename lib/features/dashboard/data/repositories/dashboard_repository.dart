import 'package:dio/dio.dart';
import '../../../../core/api/api_client.dart';
import '../models/dashboard_model.dart';

class DashboardRepository {
  final ApiClient _api;
  DashboardRepository(this._api);

  Future<DashboardStats> getStats() async {
    try {
      final res = await _api.get('/dashboard/stats');
      final data = res.data['data'] as Map<String, dynamic>;
      return DashboardStats.fromJson(data);
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }
}
