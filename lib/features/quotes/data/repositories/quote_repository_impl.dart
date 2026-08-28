import '../../../../core/network/cached_result.dart';
import '../../../../core/errors/app_exceptions.dart';
import '../../domain/entities/quote.dart';
import '../../domain/repositories/quote_repository.dart';
import '../datasources/quote_local_data_source.dart';
import '../datasources/quote_remote_data_source.dart';

class QuoteRepositoryImpl implements QuoteRepository {
  final QuoteRemoteDataSource remoteDataSource;
  final QuoteLocalDataSource localDataSource;

  const QuoteRepositoryImpl(this.remoteDataSource, this.localDataSource);

  @override
  Future<CachedResult<List<Quote>>> getQuotes() async {
    try {
      final models = await remoteDataSource.fetchQuotes();
      await localDataSource.cacheQuotes(models);
      return CachedResult(models.map((m) => m.toEntity()).toList(), isFromCache: false);
    } on NetworkException {
      final cached = localDataSource.getCachedQuotes();
      if (cached.isEmpty) rethrow;
      return CachedResult(cached.map((m) => m.toEntity()).toList(), isFromCache: true);
    }
  }
}
