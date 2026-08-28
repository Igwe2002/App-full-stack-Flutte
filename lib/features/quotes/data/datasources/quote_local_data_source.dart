import 'package:hive/hive.dart';
import '../../../../core/storage/hive_service.dart';
import '../models/quote_model.dart';

class QuoteLocalDataSource {
  Box get _box => Hive.box(HiveService.quotesBox);

  Future<void> cacheQuotes(List<QuoteModel> quotes) async {
    await _box.put('all', quotes.map((q) => q.toJson()).toList());
  }

  List<QuoteModel> getCachedQuotes() {
    final raw = _box.get('all');
    if (raw == null) return [];
    return (raw as List)
        .map((e) => QuoteModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }
}
