import 'package:dio/dio.dart';
import '../../../../core/api/api_client.dart';
import '../models/supplier_model.dart';

class SuppliersRepository {
  final ApiClient _api;
  SuppliersRepository(this._api);

  Future<List<SupplierModel>> getSuppliers() async {
    try {
      final res = await _api.get('/suppliers');
      final list = res.data['data'] as List<dynamic>;
      return list.map((e) => SupplierModel.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  Future<SupplierModel> getSupplier(String id) async {
    try {
      final res = await _api.get('/suppliers/$id');
      return SupplierModel.fromJson(res.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  Future<SupplierModel> createSupplier(Map<String, dynamic> data) async {
    try {
      final res = await _api.post('/suppliers', data: data);
      return SupplierModel.fromJson(res.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  Future<SupplierModel> updateSupplier(String id, Map<String, dynamic> data) async {
    try {
      final res = await _api.patch('/suppliers/$id', data: data);
      return SupplierModel.fromJson(res.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  Future<void> deleteSupplier(String id) async {
    try {
      await _api.delete('/suppliers/$id');
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  Future<SupplierModel> assessSupplier(String id) async {
    try {
      final res = await _api.post('/suppliers/$id/assess');
      return SupplierModel.fromJson(res.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }
}
