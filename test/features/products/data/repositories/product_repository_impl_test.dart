import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:fullstack_app/core/errors/app_exceptions.dart';
import 'package:fullstack_app/features/products/data/datasources/product_local_data_source.dart';
import 'package:fullstack_app/features/products/data/datasources/product_remote_data_source.dart';
import 'package:fullstack_app/features/products/data/models/product_model.dart';
import 'package:fullstack_app/features/products/data/repositories/product_repository_impl.dart';

class MockProductRemoteDataSource extends Mock implements ProductRemoteDataSource {}

class MockProductLocalDataSource extends Mock implements ProductLocalDataSource {}

void main() {
  late MockProductRemoteDataSource remote;
  late MockProductLocalDataSource local;
  late ProductRepositoryImpl repository;

  const product = ProductModel(
    id: 1,
    title: 'iPhone 15',
    description: 'Un bon téléphone',
    price: 999.99,
    category: 'smartphones',
    thumbnail: '',
    rating: 4.5,
    brand: 'Apple',
    stock: 10,
  );

  setUp(() {
    remote = MockProductRemoteDataSource();
    local = MockProductLocalDataSource();
    repository = ProductRepositoryImpl(remote, local);
  });

  group('getProducts', () {
    test('retourne les données distantes et les met en cache quand le réseau fonctionne',
        () async {
      when(() => remote.fetchProducts()).thenAnswer((_) async => [product]);
      when(() => local.cacheProducts([product])).thenAnswer((_) async {});

      final result = await repository.getProducts();

      expect(result.isFromCache, isFalse);
      expect(result.data, hasLength(1));
      expect(result.data.first.title, 'iPhone 15');
      verify(() => local.cacheProducts([product])).called(1);
    });

    test('se replie sur le cache local si le réseau est indisponible', () async {
      when(() => remote.fetchProducts()).thenThrow(const NetworkException());
      when(() => local.getCachedProducts()).thenReturn([product]);

      final result = await repository.getProducts();

      expect(result.isFromCache, isTrue);
      expect(result.data.first.title, 'iPhone 15');
    });

    test('relance l\'exception réseau si hors-ligne et cache vide', () async {
      when(() => remote.fetchProducts()).thenThrow(const NetworkException());
      when(() => local.getCachedProducts()).thenReturn([]);

      expect(() => repository.getProducts(), throwsA(isA<NetworkException>()));
    });

    test('propage une ServerException sans tenter le cache (ce n\'est pas un problème réseau)',
        () async {
      when(() => remote.fetchProducts())
          .thenThrow(const ServerException('Erreur serveur', statusCode: 500));

      expect(() => repository.getProducts(), throwsA(isA<ServerException>()));
      verifyNever(() => local.getCachedProducts());
    });
  });
}
