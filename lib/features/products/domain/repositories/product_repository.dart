import '../../../../core/network/cached_result.dart';
import '../entities/product.dart';

abstract class ProductRepository {
  /// Récupère la liste des produits. En cas de panne réseau, se replie
  /// automatiquement sur les données mises en cache lors du dernier
  /// appel réussi (voir `isFromCache` dans le résultat).
  Future<CachedResult<List<Product>>> getProducts();

  /// Récupère un produit par son id. En mode hors-ligne, cherche
  /// d'abord dans le cache de la liste avant d'échouer.
  Future<CachedResult<Product>> getProductById(int id);
}
