import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/api/api_provider.dart';
import '../../data/models/supplier_model.dart';
import '../../data/repositories/suppliers_repository.dart';

final suppliersRepositoryProvider = Provider<SuppliersRepository>((ref) {
  return SuppliersRepository(ref.watch(apiClientProvider));
});

final suppliersProvider = FutureProvider<List<SupplierModel>>((ref) async {
  return ref.watch(suppliersRepositoryProvider).getSuppliers();
});

final supplierDetailProvider =
    FutureProvider.family<SupplierModel, String>((ref, id) async {
  return ref.watch(suppliersRepositoryProvider).getSupplier(id);
});
