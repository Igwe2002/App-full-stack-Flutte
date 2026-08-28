import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/cached_result.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/datasources/post_local_data_source.dart';
import '../../data/datasources/post_remote_data_source.dart';
import '../../data/repositories/post_repository_impl.dart';
import '../../domain/entities/post.dart';
import '../../domain/repositories/post_repository.dart';

final postRemoteDataSourceProvider = Provider<PostRemoteDataSource>((ref) {
  return PostRemoteDataSource(ref.watch(dioProvider));
});

final postLocalDataSourceProvider = Provider<PostLocalDataSource>((ref) {
  return PostLocalDataSource();
});

final postRepositoryProvider = Provider<PostRepository>((ref) {
  return PostRepositoryImpl(
    ref.watch(postRemoteDataSourceProvider),
    ref.watch(postLocalDataSourceProvider),
  );
});

final postsProvider = FutureProvider.autoDispose<CachedResult<List<Post>>>((ref) {
  return ref.watch(postRepositoryProvider).getPosts();
});
