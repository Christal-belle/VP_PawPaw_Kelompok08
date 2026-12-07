import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../../domain/models/Shop&Wallet/inventory_entry.dart';
import '../../../domain/models/Shop&Wallet/item_catalog.dart';
import '../../../domain/models/Shop&Wallet/shop_rules.dart';
import '../../../domain/repositories/Shop&Wallet/inventory_repository.dart';
import '../../services/save_queue.dart';
import '../../services/storage_service.dart';

class InventoryRepositoryImpl extends ChangeNotifier implements InventoryRepository {
  InventoryRepositoryImpl(StorageService storage) : _storage = storage, _queue = SaveQueue(storage, _key);
  static const _key = 'inventory';
  final StorageService _storage;
  final SaveQueue _queue;
  final Map<String, List<int>> _prices = {};

  Future<void> restore() async {
    final raw = await _storage.getString(_key);
    _prices.clear();
    if (raw == null) {
      _prices['biskuit'] = List.filled(ShopRules.initialBiscuits,
          ItemCatalog.byId('biskuit').price, growable: true);
      _save();
      await flush();
    } else {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      for (final entry in data.entries) {
        final value = entry.value;
        final prices = value is int
            ? List.filled(value, ItemCatalog.byId(entry.key).price, growable: true)
            : List<int>.from(value as List);
        if (prices.isNotEmpty) _prices[entry.key] = prices;
      }
      _save();
      await flush();
    }
    notifyListeners();
  }
  @override
  List<InventoryEntry> get entries => List.unmodifiable(_prices.entries.map(
          (e) => InventoryEntry(item: ItemCatalog.byId(e.key).copyWith(price: e.value.first),
          quantity: e.value.length)));
  @override
  int get totalItems => _prices.values.fold(0, (sum, prices) => sum + prices.length);
  @override
  int count(String itemId) => _prices[itemId]?.length ?? 0;
  @override
  bool canAdd(String itemId, int quantity) {
    ItemCatalog.byId(itemId);
    return quantity > 0 && totalItems + quantity <= ShopRules.capacity &&
        (itemId != 'bola' || count(itemId) + quantity <= ShopRules.maxBalls);
  }
  @override
  bool addItem(String itemId, int quantity, {int? purchasePrice}) {
    if (!canAdd(itemId, quantity)) return false;
    final price = purchasePrice ?? ItemCatalog.byId(itemId).price;
    if (price < 0) return false;
    (_prices[itemId] ??= []).addAll(List.filled(quantity, price));
    _changed();
    return true;
  }
  @override
  bool removeItem(String itemId, int quantity, {bool newestFirst = false}) {
    if (quantity <= 0 || count(itemId) < quantity) return false;
    final prices = _prices[itemId]!;
    if (newestFirst) {
      prices.removeRange(prices.length - quantity, prices.length);
    } else {
      prices.removeRange(0, quantity);
    }
    if (prices.isEmpty) _prices.remove(itemId);
    _changed();
    return true;
  }
  void _save() => _queue.save(jsonEncode(_prices));
  void _changed() { _save(); notifyListeners(); }
  @override
  Future<void> flush() => _queue.flush();
}