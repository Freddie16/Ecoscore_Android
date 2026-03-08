import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/api/api_provider.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';

// ── Repository provider ───────────────────────────────────────────────────
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(apiClientProvider));
});

// ── Auth state: holds current UserModel or null ───────────────────────────
final authStateProvider = AsyncNotifierProvider<AuthNotifier, UserModel?>(() {
  return AuthNotifier();
});

class AuthNotifier extends AsyncNotifier<UserModel?> {
  @override
  Future<UserModel?> build() async {
    // On app start, try to restore session from stored token
    final repo = ref.read(authRepositoryProvider);
    final hasToken = await repo.hasToken();
    if (!hasToken) return null;
    try {
      return await repo.getMe();
    } catch (_) {
      await repo.logout();
      return null;
    }
  }

  Future<void> login(String email, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(authRepositoryProvider);
      return await repo.login(email: email, password: password);
    });
  }

  Future<void> register(String businessName, String email, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(authRepositoryProvider);
      return await repo.register(
        businessName: businessName,
        email: email,
        password: password,
      );
    });
  }

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    state = const AsyncData(null);
  }

  Future<void> refreshUser() async {
    final repo = ref.read(authRepositoryProvider);
    final user = await repo.getMe();
    state = AsyncData(user);
  }
}
