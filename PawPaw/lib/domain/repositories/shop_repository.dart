import '../models/item.dart';

abstract class ShopRepository {
  Future<List<Item>> fetchCatalog();
  Future<void> purchase(String itemId, int quantity);
}