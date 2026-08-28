import 'package:hive_flutter/hive_flutter.dart';

/// Centralise l'initialisation de Hive et le nom des "boxes".
///
/// On stocke directement des `List<Map>` obtenues via `toJson()` /
/// `fromJson()` sur les modèles : Hive gère nativement les types
/// primitifs (String, int, double, bool, List, Map), donc aucun
/// TypeAdapter généré par build_runner n'est nécessaire ici.
class HiveService {
  HiveService._();

  static const String productsBox = 'products_box';
  static const String quotesBox = 'quotes_box';
  static const String postsBox = 'posts_box';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(productsBox);
    await Hive.openBox(quotesBox);
    await Hive.openBox(postsBox);
  }
}
