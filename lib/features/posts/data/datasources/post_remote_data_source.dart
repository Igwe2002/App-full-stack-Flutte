import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/network_exceptions.dart';
import '../models/post_model.dart';

class PostRemoteDataSource {
  final Dio dio;
  const PostRemoteDataSource(this.dio);

  Future<List<PostModel>> fetchPosts() {
    return guardDioCall(() async {
      final response = await dio.get(ApiConstants.posts, queryParameters: {'limit': 30});
      final list = (response.data['posts'] as List).cast<Map<String, dynamic>>();
      return list.map(PostModel.fromJson).toList();
    });
  }
}
