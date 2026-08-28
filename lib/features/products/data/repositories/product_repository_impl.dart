import '../../../../core/errors/app_exceptions.dart';
import '../../../../core/network/cached_result.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_local_data_source.dart';
import '../datasources/product_remote_data_source.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource remoteDataSource;
  final ProductLocalDataSource localDataSource;

  const ProductRepositoryImpl(this.remoteDataSource, this.localDataSource);

  @override
  Future<CachedResult<List<Product>>> getProducts() async {
    try {
      final models = await remoteDataSource.fetchProducts();
      await localDataSource.cacheProducts(models);
      return CachedResult(
        models.map((m) => m.toEntity()).toList(),
        isFromCache: false,
      );
    } on NetworkException {
      final cached = localDataSource.getCachedProducts();
      if (cached.isEmpty) {
        // Pas de réseau ET rien en cache : on ne peut rien montrer.
        rethrow;
      }
      return CachedResult(
        cached.map((m) => m.toEntity()).toList(),
        isFromCache: true,
      );
    }
    // ServerException / UnauthorizedException remontent telles quelles :
    // ce ne sont pas des pannes réseau, l'utilisateur doit voir l'erreur.
  }

  @override
  Future<CachedResult<Product>> getProductById(int id) async {
    try {
      final model = await remoteDataSource.fetchProductById(id);
      return CachedResult(model.toEntity(), isFromCache: false);
    } on NetworkException {
      final cached = localDataSource.getCachedProducts();
      final match = cached.where((p) => p.id == id);
      if (match.isEmpty) rethrow;
      return CachedResult(match.first.toEntity(), isFromCache: true);
    }
  }
}
