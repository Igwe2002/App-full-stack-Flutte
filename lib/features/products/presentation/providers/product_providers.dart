import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/cached_result.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/datasources/product_local_data_source.dart';
import '../../data/datasources/product_remote_data_source.dart';
import '../../data/repositories/product_repository_impl.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';

final productRemoteDataSourceProvider = Provider<ProductRemoteDataSource>((ref) {
  return ProductRemoteDataSource(ref.watch(dioProvider));
});

final productLocalDataSourceProvider = Provider<ProductLocalDataSource>((ref) {
  return ProductLocalDataSource();
});

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepositoryImpl(
    ref.watch(productRemoteDataSourceProvider),
    ref.watch(productLocalDataSourceProvider),
  );
});

final productsProvider = FutureProvider.autoDispose<CachedResult<List<Product>>>((ref) {
  return ref.watch(productRepositoryProvider).getProducts();
});

final productDetailProvider =
    FutureProvider.autoDispose.family<CachedResult<Product>, int>((ref, id) {
  return ref.watch(productRepositoryProvider).getProductById(id);
});
