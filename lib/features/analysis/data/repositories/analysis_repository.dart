import 'package:dio/dio.dart';
import '../../../../core/api/api_client.dart';
import '../models/esg_report_model.dart';

class AnalysisRepository {
  final ApiClient _api;
  AnalysisRepository(this._api);

  Future<ESGReport> runAudit(String rawData) async {
    try {
      final res = await _api.post('/analysis/audit', data: {'rawData': rawData});
      final data = res.data['data'] as Map<String, dynamic>;
      return ESGReport.fromJson(data);
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  Future<List<ESGReport>> getReports() async {
    try {
      final res = await _api.get('/analysis/reports');
      final list = res.data['data'] as List<dynamic>;
      return list.map((e) => ESGReport.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  Future<ESGReport?> getLatestReport() async {
    try {
      final res = await _api.get('/analysis/reports/latest');
      final data = res.data['data'];
      if (data == null) return null;
      return ESGReport.fromJson(data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }
}
