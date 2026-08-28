import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/widgets/status_widgets.dart';
import '../providers/quote_providers.dart';

class QuoteListScreen extends ConsumerWidget {
  const QuoteListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quotesAsync = ref.watch(quotesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Citations')),
      body: quotesAsync.when(
        data: (result) => Column(
          children: [
            if (result.isFromCache) const OfflineBanner(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => ref.refresh(quotesProvider.future),
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: result.data.length,
                  separatorBuilder: (_, __) => const Divider(),
                  itemBuilder: (context, index) {
                    final quote = result.data[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('"${quote.text}"',
                              style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 16)),
                          const SizedBox(height: 6),
                          Text('— ${quote.author}',
                              style: Theme.of(context).textTheme.bodySmall),
                        ],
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
          onRetry: () => ref.invalidate(quotesProvider),
        ),
      ),
    );
  }
}
