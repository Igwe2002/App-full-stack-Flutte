import 'package:hive/hive.dart';
import '../../../../core/storage/hive_service.dart';
import '../models/product_model.dart';

/// Encapsule toute la lecture/écriture du cache Hive pour les produits,
/// pour que le repository n'ait jamais à connaître Hive directement.
class ProductLocalDataSource {
  Box get _box => Hive.box(HiveService.productsBox);

  Future<void> cacheProducts(List<ProductModel> products) async {
    await _box.put('all', products.map((p) => p.toJson()).toList());
  }

  List<ProductModel> getCachedProducts() {
    final raw = _box.get('all');
    if (raw == null) return [];
    return (raw as List)
        .map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }
}
