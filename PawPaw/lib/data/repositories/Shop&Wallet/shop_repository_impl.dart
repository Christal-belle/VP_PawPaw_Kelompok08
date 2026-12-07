import 'dart:math';
import '../../../domain/models/Shop&Wallet/item.dart';
import '../../../domain/models/Shop&Wallet/shop_rules.dart';
import '../../../domain/repositories/Shop&Wallet/shop_repository.dart';
import '../../services/shop_service.dart';

class ShopRepositoryImpl implements ShopRepository {
  ShopRepositoryImpl(this._service, {Random? random}) : _random = random ?? Random();
  final ShopService _service;
  final Random _random;

  @override
  Future<List<Item>> fetchCatalog() async {
    final raw = await _service.fetchCatalog();
    return List.unmodifiable(raw.map((json) {
      final item = Item.fromJson(json);
      return item.copyWith(price: ShopRules.floatingPrice(item.price,
          increase: _random.nextBool()));
    }));
  }

  @override
  Future<void> purchase(String itemId, int quantity) => _service.purchase(itemId, quantity);
}