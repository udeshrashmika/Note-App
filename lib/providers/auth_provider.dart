import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/network/api_client.dart';
import '../data/repositories/auth_repository.dart';

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return AuthRepository(apiClient);
});

class AuthNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    try {
      final repo = ref.watch(authRepositoryProvider);
      return await repo.isAuthenticated();
    } catch (e) {
      return false;
    }
  }

  Future<void> login() async {
    state = const AsyncLoading();
    try {
      final repo = ref.read(authRepositoryProvider);

      await repo.init();

      final success = await repo.loginWithGoogle();
      state = AsyncData(success);
    } catch (e, stack) {
      state = AsyncError(e, stack);
    }
  }

  Future<void> logout() async {
    state = const AsyncLoading();
    try {
      final repo = ref.read(authRepositoryProvider);
      await repo.logout();
      state = const AsyncData(false);
    } catch (e, stack) {
      state = AsyncError(e, stack);
    }
  }
}

final authProvider = AsyncNotifierProvider<AuthNotifier, bool>(
  AuthNotifier.new,
);
