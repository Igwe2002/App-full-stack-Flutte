import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/widgets/status_widgets.dart';
import '../providers/post_providers.dart';

class PostListScreen extends ConsumerWidget {
  const PostListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final postsAsync = ref.watch(postsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Articles')),
      body: postsAsync.when(
        data: (result) => Column(
          children: [
            if (result.isFromCache) const OfflineBanner(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => ref.refresh(postsProvider.future),
                child: ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: result.data.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 4),
                  itemBuilder: (context, index) {
                    final post = result.data[index];
                    return Card(
                      child: ListTile(
                        title: Text(post.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                        subtitle: Text(post.body, maxLines: 2, overflow: TextOverflow.ellipsis),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(children: [
                              const Icon(Icons.favorite, size: 14, color: Colors.redAccent),
                              const SizedBox(width: 4),
                              Text('${post.likes}'),
                            ]),
                            const SizedBox(height: 4),
                            Row(children: [
                              const Icon(Icons.visibility, size: 14),
                              const SizedBox(width: 4),
                              Text('${post.views}'),
                            ]),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => ErrorView(
          message: error.toString(),
          onRetry: () => ref.invalidate(postsProvider),
        ),
      ),
    );
  }
}
