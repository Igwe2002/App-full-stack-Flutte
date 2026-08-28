import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/network_exceptions.dart';
import '../models/product_model.dart';

class ProductRemoteDataSource {
  final Dio dio;
  const ProductRemoteDataSource(this.dio);

  Future<List<ProductModel>> fetchProducts() {
    return guardDioCall(() async {
      final response = await dio.get(
        ApiConstants.products,
        queryParameters: {'limit': 30},
      );
      final list = (response.data['products'] as List).cast<Map<String, dynamic>>();
      return list.map(ProductModel.fromJson).toList();
    });
  }

  Future<ProductModel> fetchProductById(int id) {
    return guardDioCall(() async {
      final response = await dio.get('${ApiConstants.products}/$id');
      return ProductModel.fromJson(response.data as Map<String, dynamic>);
    });
  }
}
