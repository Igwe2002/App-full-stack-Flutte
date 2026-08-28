/// DummyJSON est une API REST publique et gratuite, sans clé API à
/// configurer. Elle fournit à la fois de l'authentification (JWT +
/// refresh token) et plusieurs ressources de données (products, posts,
/// quotes...), ce qui la rend idéale pour démontrer une architecture
/// complète sans avoir à héberger un backend.
/// Documentation : https://dummyjson.com/docs
class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://dummyjson.com';

  // Auth
  static const String login = '/auth/login';
  static const String me = '/auth/me';
  static const String refresh = '/auth/refresh';
  static const String usersAdd = '/users/add';

  // Data
  static const String products = '/products';
  static const String quotes = '/quotes';
  static const String posts = '/posts';
}
