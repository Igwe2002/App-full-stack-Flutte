/// Entité de domaine : représente l'utilisateur connecté, sans aucune
/// dépendance à la façon dont ces données ont été obtenues (JSON, API...).
class AuthUser {
  final int id;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final String image;

  const AuthUser({
    required this.id,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.image,
  });

  String get fullName => '$firstName $lastName';
}
