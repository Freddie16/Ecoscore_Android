import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/api/api_provider.dart';
import '../../data/models/marketplace_model.dart';
import '../../data/repositories/marketplace_repository.dart';

final marketplaceRepositoryProvider = Provider<MarketplaceRepository>((ref) {
  return MarketplaceRepository(ref.watch(apiClientProvider));
});

final fundsProvider = FutureProvider<List<GreenFund>>((ref) async {
  return ref.watch(marketplaceRepositoryProvider).getFunds();
});

final applicationsProvider = FutureProvider<List<FundApplication>>((ref) async {
  return ref.watch(marketplaceRepositoryProvider).getApplications();
});
