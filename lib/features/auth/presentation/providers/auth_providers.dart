import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/errors/app_exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/session_events.dart';
import '../../data/datasources/auth_remote_data_source.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  return AuthRemoteDataSource(ref.watch(dioProvider));
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    ref.watch(authRemoteDataSourceProvider),
    ref.watch(tokenStorageProvider),
  );
});

/// État d'authentification global de l'application :
/// - `AsyncValue.loading()` pendant la vérification de session au démarrage,
/// - `AsyncValue.data(user)` si connecté,
/// - `AsyncValue.data(null)` si déconnecté,
/// - `AsyncValue.error(...)` si la tentative de connexion a échoué.
class AuthController extends StateNotifier<AsyncValue<AuthUser?>> {
  final AuthRepository _repository;
  late final StreamSubscription<void> _sessionExpiredSubscription;

  AuthController(this._repository) : super(const AsyncValue.loading()) {
    _restoreSession();
    // Déconnecte automatiquement si core/network signale que le refresh
    // token a expiré (voir SessionEvents pour éviter un import circulaire).
    _sessionExpiredSubscription =
        SessionEvents.onSessionExpired.listen((_) => logout());
  }

  @override
  void dispose() {
    _sessionExpiredSubscription.cancel();
    super.dispose();
  }

  Future<void> _restoreSession() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _repository.tryAutoLogin());
  }

  Future<void> login(String username, String password) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _repository.login(username, password));
  }

  /// Retourne `null` en cas de succès, ou un message d'erreur à afficher
  /// à l'utilisateur en cas d'échec. Ne modifie pas [state] : le
  /// register ne connecte pas automatiquement (voir README).
  Future<String?> register({
    required String firstName,
    required String lastName,
    required String username,
    required String email,
    required String password,
  }) async {
    try {
      await _repository.register(
        firstName: firstName,
        lastName: lastName,
        username: username,
        email: email,
        password: password,
      );
      return null;
    } on AppException catch (e) {
      return e.message;
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    state = const AsyncValue.data(null);
  }
}

final authControllerProvider =
    StateNotifierProvider<AuthController, AsyncValue<AuthUser?>>((ref) {
  return AuthController(ref.watch(authRepositoryProvider));
});