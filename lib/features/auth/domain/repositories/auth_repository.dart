import '../entities/auth_user.dart';

/// Contrat que doit respecter n'importe quelle implémentation du
/// repository d'authentification. La couche `presentation` ne dépend
/// que de cette interface, jamais de l'implémentation concrète
/// (principe d'inversion de dépendance de la Clean Architecture).
abstract class AuthRepository {
  /// Tente de se connecter avec un couple username/password.
  /// Lève une [AppException] en cas d'échec (identifiants invalides,
  /// pas de réseau, erreur serveur...).
  Future<AuthUser> login(String username, String password);

  /// Vérifie s'il existe déjà une session valide (token stocké
  /// localement) et récupère les infos utilisateur associées.
  /// Retourne `null` si aucune session valide n'existe.
  Future<AuthUser?> tryAutoLogin();

  /// Simule la création d'un compte. L'API de démonstration utilisée
  /// (DummyJSON) ne persiste pas réellement les nouveaux comptes créés :
  /// voir le README pour le détail de cette limitation assumée.
  Future<void> register({
    required String firstName,
    required String lastName,
    required String username,
    required String email,
    required String password,
  });

  Future<void> logout();
}
