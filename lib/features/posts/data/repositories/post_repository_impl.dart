import '../../../../core/network/cached_result.dart';
import '../../../../core/errors/app_exceptions.dart';
import '../../domain/entities/post.dart';
import '../../domain/repositories/post_repository.dart';
import '../datasources/post_local_data_source.dart';
import '../datasources/post_remote_data_source.dart';

class PostRepositoryImpl implements PostRepository {
  final PostRemoteDataSource remoteDataSource;
  final PostLocalDataSource localDataSource;

  const PostRepositoryImpl(this.remoteDataSource, this.localDataSource);

  @override
  Future<CachedResult<List<Post>>> getPosts() async {
    try {
      final models = await remoteDataSource.fetchPosts();
      await localDataSource.cachePosts(models);
      return CachedResult(models.map((m) => m.toEntity()).toList(), isFromCache: false);
    } on NetworkException {
      final cached = localDataSource.getCachedPosts();
      if (cached.isEmpty) rethrow;
      return CachedResult(cached.map((m) => m.toEntity()).toList(), isFromCache: true);
    }
  }
}
