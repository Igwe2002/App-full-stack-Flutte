import '../../domain/entities/auth_user.dart';

/// Modèle "data" : sait se construire depuis/vers du JSON, contrairement
/// à l'entité de domaine [AuthUser] qui reste pure. Utilisé aussi pour
/// transporter les tokens juste après un login, sans les mélanger à
/// l'entité de domaine (qui n'a pas à connaître l'existence de tokens).
class AuthUserModel {
  final int id;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final String image;
  final String? accessToken;
  final String? refreshToken;

  const AuthUserModel({
    required this.id,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.image,
    this.accessToken,
    this.refreshToken,
  });

  /// Utilisé pour la réponse de `POST /auth/login`, qui inclut les tokens.
  factory AuthUserModel.fromLoginJson(Map<String, dynamic> json) {
    return AuthUserModel(
      id: json['id'] as int,
      username: json['username'] as String,
      email: json['email'] as String? ?? '',
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      image: json['image'] as String? ?? '',
      accessToken: json['accessToken'] as String?,
      refreshToken: json['refreshToken'] as String?,
    );
  }

  /// Utilisé pour la réponse de `GET /auth/me`, qui ne contient pas
  /// de tokens (on les a déjà stockés localement).
  factory AuthUserModel.fromJson(Map<String, dynamic> json) {
    return AuthUserModel(
      id: json['id'] as int,
      username: json['username'] as String,
      email: json['email'] as String? ?? '',
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      image: json['image'] as String? ?? '',
    );
  }

  AuthUser toEntity() {
    return AuthUser(
      id: id,
      username: username,
      email: email,
      firstName: firstName,
      lastName: lastName,
      image: image,
    );
  }
}
