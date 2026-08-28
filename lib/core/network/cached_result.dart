/// Enveloppe un résultat de repository en précisant s'il provient
/// du réseau (`isFromCache = false`) ou du cache local (`isFromCache =
/// true`, car l'appel réseau a échoué faute de connexion). Permet à
/// l'UI d'afficher une bannière "mode hors-ligne" sans dupliquer la
/// logique de détection dans chaque écran.
class CachedResult<T> {
  final T data;
  final bool isFromCache;

  const CachedResult(this.data, {required this.isFromCache});
}
