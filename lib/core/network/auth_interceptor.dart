import 'package:dio/dio.dart';
import '../storage/token_storage.dart';

/// Intercepteur Dio à deux responsabilités :
///
/// 1. `onRequest` : ajoute automatiquement l'en-tête
///    `Authorization: Bearer <token>` sur chaque requête, si un token
///    est présent en cache local.
///
/// 2. `onError` : si une requête échoue avec un 401 (token expiré),
///    tente de rafraîchir le token via `/auth/refresh`, puis rejoue
///    automatiquement la requête initiale avec le nouveau token.
///    Si le rafraîchissement échoue aussi, on force la déconnexion
///    via [onSessionExpired].
///
/// Le refresh est effectué avec un [Dio] séparé ([refreshDio]), sans
/// cet intercepteur, pour éviter une boucle infinie si le refresh
/// lui-même échoue avec un 401.
class AuthInterceptor extends Interceptor {
  final TokenStorage tokenStorage;
  final Dio refreshDio;
  final Future<void> Function() onSessionExpired;

  AuthInterceptor({
    required this.tokenStorage,
    required this.refreshDio,
    required this.onSessionExpired,
  });

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await tokenStorage.getAccessToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final isAuthEndpoint = err.requestOptions.path.contains('/auth/');
    final is401 = err.response?.statusCode == 401;

    if (!is401 || isAuthEndpoint) {
      // Erreur classique, ou erreur venant déjà d'un endpoint d'auth
      // (login/refresh eux-mêmes) : pas de tentative de refresh.
      handler.next(err);
      return;
    }

    final refreshToken = await tokenStorage.getRefreshToken();
    if (refreshToken == null) {
      await onSessionExpired();
      handler.next(err);
      return;
    }

    try {
      final response = await refreshDio.post(
        '/auth/refresh',
        data: {'refreshToken': refreshToken},
      );
      final newAccessToken = response.data['accessToken'] as String;
      final newRefreshToken = response.data['refreshToken'] as String;
      await tokenStorage.saveTokens(
        accessToken: newAccessToken,
        refreshToken: newRefreshToken,
      );

      // Rejoue la requête initiale avec le nouveau token.
      final retryOptions = err.requestOptions;
      retryOptions.headers['Authorization'] = 'Bearer $newAccessToken';
      final retryResponse = await refreshDio.fetch(retryOptions);
      handler.resolve(retryResponse);
    } catch (_) {
      // Le refresh a lui-même échoué : session définitivement expirée.
      await tokenStorage.clearTokens();
      await onSessionExpired();
      handler.next(err);
    }
  }
}
