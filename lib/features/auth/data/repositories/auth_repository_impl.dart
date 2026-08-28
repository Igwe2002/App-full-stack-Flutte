import '../../../../core/errors/app_exceptions.dart';
import '../../../../core/storage/token_storage.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final TokenStorage tokenStorage;

  const AuthRepositoryImpl(this.remoteDataSource, this.tokenStorage);

  @override
  Future<AuthUser> login(String username, String password) async {
    final model = await remoteDataSource.login(username, password);
    if (model.accessToken == null || model.refreshToken == null) {
      throw const ServerException('Réponse de connexion invalide.');
    }
    await tokenStorage.saveTokens(
      accessToken: model.accessToken!,
      refreshToken: model.refreshToken!,
    );
    return model.toEntity();
  }

  @override
  Future<AuthUser?> tryAutoLogin() async {
    final token = await tokenStorage.getAccessToken();
    if (token == null) return null;

    try {
      final model = await remoteDataSource.getMe();
      return model.toEntity();
    } on AppException {
      // Token invalide/expiré et non récupérable : on nettoie et on
      // repart sur un état déconnecté plutôt que de rester bloqué.
      await tokenStorage.clearTokens();
      return null;
    }
  }

  @override
  Future<void> register({
    required String firstName,
    required String lastName,
    required String username,
    required String email,
    required String password,
  }) {
    return remoteDataSource.register({
      'firstName': firstName,
      'lastName': lastName,
      'username': username,
      'email': email,
      'password': password,
    });
  }

  @override
  Future<void> logout() {
    return tokenStorage.clearTokens();
  }
}
