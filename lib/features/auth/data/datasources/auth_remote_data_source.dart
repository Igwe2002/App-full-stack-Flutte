import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/network_exceptions.dart';
import '../models/auth_user_model.dart';

/// Seule classe de tout le projet à parler directement à Dio pour
/// l'authentification. Toute erreur Dio est convertie en [AppException]
/// via [guardDioCall], jamais laissée telle quelle.
class AuthRemoteDataSource {
  final Dio dio;
  const AuthRemoteDataSource(this.dio);

  Future<AuthUserModel> login(String username, String password) {
    return guardDioCall(() async {
      final response = await dio.post(
        ApiConstants.login,
        data: {
          'username': username,
          'password': password,
          'expiresInMins': 30,
        },
      );
      return AuthUserModel.fromLoginJson(response.data as Map<String, dynamic>);
    });
  }

  Future<AuthUserModel> getMe() {
    return guardDioCall(() async {
      final response = await dio.get(ApiConstants.me);
      return AuthUserModel.fromJson(response.data as Map<String, dynamic>);
    });
  }

  /// DummyJSON simule la création d'utilisateur : la requête réussit et
  /// renvoie un objet avec un nouvel id, mais rien n'est réellement
  /// persisté côté serveur (voir README).
  Future<void> register(Map<String, dynamic> body) {
    return guardDioCall(() async {
      await dio.post(ApiConstants.usersAdd, data: body);
    });
  }
}
