import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/network_exceptions.dart';
import '../models/quote_model.dart';

class QuoteRemoteDataSource {
  final Dio dio;
  const QuoteRemoteDataSource(this.dio);

  Future<List<QuoteModel>> fetchQuotes() {
    return guardDioCall(() async {
      final response = await dio.get(ApiConstants.quotes, queryParameters: {'limit': 30});
      final list = (response.data['quotes'] as List).cast<Map<String, dynamic>>();
      return list.map(QuoteModel.fromJson).toList();
    });
  }
}
