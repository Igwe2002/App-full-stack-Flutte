import 'package:dio/dio.dart';
import '../errors/app_exceptions.dart';

/// Exécute un appel Dio et convertit toute [DioException] en une
/// [AppException] typée et compréhensible, utilisée par TOUTES les
/// datasources distantes de l'application. C'est ce qui permet de
/// distinguer proprement, plus haut dans les repositories :
/// - une vraie panne réseau (-> on peut se replier sur le cache),
/// - une erreur serveur (-> on affiche un message d'erreur),
/// - une session expirée (-> on force la déconnexion).
Future<T> guardDioCall<T>(Future<T> Function() request) async {
  try {
    return await request();
  } on DioException catch (e) {
    switch (e.type) {
      case DioExceptionType.connectionError:
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        throw const NetworkException();
      default:
        final statusCode = e.response?.statusCode;
        if (statusCode == 401) {
          throw const UnauthorizedException();
        }
        final serverMessage = _extractServerMessage(e) ?? 'Une erreur est survenue.';
        throw ServerException(serverMessage, statusCode: statusCode);
    }
  }
}

String? _extractServerMessage(DioException e) {
  final data = e.response?.data;
  if (data is Map && data['message'] is String) {
    return data['message'] as String;
  }
  return e.message;
}