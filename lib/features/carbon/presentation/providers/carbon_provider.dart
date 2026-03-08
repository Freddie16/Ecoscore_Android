import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/api/api_provider.dart';
import '../../data/models/carbon_model.dart';
import '../../data/repositories/carbon_repository.dart';

final carbonRepositoryProvider = Provider<CarbonRepository>((ref) {
  return CarbonRepository(ref.watch(apiClientProvider));
});

final carbonProvider = FutureProvider<CarbonSummary>((ref) async {
  return ref.watch(carbonRepositoryProvider).getAll();
});
