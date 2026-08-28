import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/cached_result.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/datasources/quote_local_data_source.dart';
import '../../data/datasources/quote_remote_data_source.dart';
import '../../data/repositories/quote_repository_impl.dart';
import '../../domain/entities/quote.dart';
import '../../domain/repositories/quote_repository.dart';

final quoteRemoteDataSourceProvider = Provider<QuoteRemoteDataSource>((ref) {
  return QuoteRemoteDataSource(ref.watch(dioProvider));
});

final quoteLocalDataSourceProvider = Provider<QuoteLocalDataSource>((ref) {
  return QuoteLocalDataSource();
});

final quoteRepositoryProvider = Provider<QuoteRepository>((ref) {
  return QuoteRepositoryImpl(
    ref.watch(quoteRemoteDataSourceProvider),
    ref.watch(quoteLocalDataSourceProvider),
  );
});

final quotesProvider = FutureProvider.autoDispose<CachedResult<List<Quote>>>((ref) {
  return ref.watch(quoteRepositoryProvider).getQuotes();
});
