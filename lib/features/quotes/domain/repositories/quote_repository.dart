import '../../../../core/network/cached_result.dart';
import '../entities/quote.dart';

abstract class QuoteRepository {
  Future<CachedResult<List<Quote>>> getQuotes();
}
