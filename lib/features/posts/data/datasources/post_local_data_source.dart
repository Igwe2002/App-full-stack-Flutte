import 'package:hive/hive.dart';
import '../../../../core/storage/hive_service.dart';
import '../models/post_model.dart';

class PostLocalDataSource {
  Box get _box => Hive.box(HiveService.postsBox);

  Future<void> cachePosts(List<PostModel> posts) async {
    await _box.put('all', posts.map((p) => p.toJson()).toList());
  }

  List<PostModel> getCachedPosts() {
    final raw = _box.get('all');
    if (raw == null) return [];
    return (raw as List)
        .map((e) => PostModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }
}
