/// Exception de base de l'application. Toutes les erreurs remontées par
/// les couches data/domain héritent de celle-ci, avec un message déjà
/// prêt à être affiché à l'utilisateur.
abstract class AppException implements Exception {
  final String message;
  const AppException(this.message);

  @override
  String toString() => message;
}

/// Pas de connexion internet, timeout, hôte injoignable...
/// C'est ce type d'erreur qui déclenche le repli sur le cache local
/// (mode hors-ligne).
class NetworkException extends AppException {
  const NetworkException([super.message = 'Pas de connexion internet.']);
}

/// Le serveur a répondu, mais avec une erreur (400, 404, 500...).
/// On ne bascule PAS sur le cache dans ce cas : ce n'est pas un problème
/// réseau, l'utilisateur doit être informé de l'erreur réelle.
class ServerException extends AppException {
  final int? statusCode;
  const ServerException(super.message, {this.statusCode});
}

/// Session expirée / non authentifiée, et le rafraîchissement du token
/// a lui-même échoué.
class UnauthorizedException extends AppException {
  const UnauthorizedException([super.message = 'Session expirée, reconnecte-toi.']);
}

/// Erreur de lecture/écriture du cache local (Hive).
class CacheException extends AppException {
  const CacheException([super.message = "Erreur de lecture du cache local."]);
}
