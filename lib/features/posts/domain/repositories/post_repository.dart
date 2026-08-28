import '../../../../core/network/cached_result.dart';
import '../entities/post.dart';

abstract class PostRepository {
  Future<CachedResult<List<Post>>> getPosts();
}
