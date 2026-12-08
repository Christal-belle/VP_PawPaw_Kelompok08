import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_application_1/domain/models/Shop&Wallet/inventory_entry.dart';
import 'package:flutter_application_1/domain/models/Shop&Wallet/item.dart';
import 'package:flutter_application_1/domain/models/Shop&Wallet/item_catalog.dart';
import 'package:flutter_application_1/domain/models/Shop&Wallet/shop_rules.dart';
import 'package:flutter_application_1/domain/models/Shop&Wallet/wallet_transaction.dart';
import 'package:flutter_application_1/domain/repositories/Pet&Time/game_clock_repository.dart';
import 'package:flutter_application_1/domain/repositories/Shop&Wallet/inventory_repository.dart';
import 'package:flutter_application_1/domain/repositories/Shop&Wallet/shop_repository.dart';
import 'package:flutter_application_1/domain/repositories/Shop&Wallet/wallet_repository.dart';

class FakeShopRepository implements ShopRepository {
  bool failPurchase = false;
  int purchaseCalls = 0;
  String? lastItemId;
  int? lastQuantity;
  Completer<void>? purchaseGate;

  @override
  Future<List<Item>> fetchCatalog() async => [
    for (final id in ['biskuit', 'ikan', 'obat', 'vitamin', 'bola'])
      ItemCatalog.byId(id),
  ];

  @override
  Future<void> purchase(String itemId, int quantity) async {
    purchaseCalls++;
    lastItemId = itemId;
    lastQuantity = quantity;
    if (failPurchase) throw Exception('shop_busy');
    final gate = purchaseGate;
    if (gate != null) await gate.future;
  }
}

class FakeClockRepository extends ChangeNotifier
    implements GameClockRepository {
  FakeClockRepository([this.hour = 0]);
  int hour;

  @override
  Future<int> getCurrentHour() async => hour;

  @override
  Future<void> setCurrentHour(int hour) async {
    this.hour = hour;
    notifyListeners();
  }
}

class FakeWalletRepository extends ChangeNotifier implements WalletRepository {
  final List<WalletTransaction> _ledger = [];

  @override
  int get balance => 100 + _ledger.fold<int>(0, (sum, tx) => sum + tx.amount);

  @override
  List<WalletTransaction> get transactions => List.unmodifiable(_ledger);

  @override
  List<WalletTransaction> get recentTransactions =>
      List.unmodifiable(_ledger.reversed.take(20));

  @override
  bool recordTransaction({required int hour, required int amount,
    required String description}) {
    if (balance + amount < 0) return false;
    _ledger.add(WalletTransaction(hour: hour, amount: amount,
        description: description));
    notifyListeners();
    return true;
  }

  @override
  Future<void> flush() async {}
}

class FakeInventoryRepository extends ChangeNotifier
    implements InventoryRepository {
  final Map<String, List<int>> _prices = {'biskuit': [10, 10]};

  @override
  List<InventoryEntry> get entries => List.unmodifiable([
    for (final e in _prices.entries)
      InventoryEntry(item: ItemCatalog.byId(e.key).copyWith(price: e.value.first),
          quantity: e.value.length),
  ]);

  @override
  int get totalItems => _prices.values.fold<int>(0, (sum, p) => sum + p.length);

  @override
  int count(String itemId) => _prices[itemId]?.length ?? 0;

  @override
  bool canAdd(String itemId, int quantity) => quantity > 0 &&
      totalItems + quantity <= ShopRules.capacity &&
      (itemId != 'bola' || count(itemId) + quantity <= ShopRules.maxBalls);

  @override
  bool addItem(String itemId, int quantity, {int? purchasePrice}) {
    if (!canAdd(itemId, quantity)) return false;
    final price = purchasePrice ?? ItemCatalog.byId(itemId).price;
    if (price < 0) return false;
    (_prices[itemId] ??= []).addAll(List.filled(quantity, price));
    notifyListeners();
    return true;
  }

  @override
  bool removeItem(String itemId, int quantity, {bool newestFirst = false}) {
    if (quantity <= 0 || count(itemId) < quantity) return false;
    final prices = _prices[itemId]!;
    final start = newestFirst ? prices.length - quantity : 0;
    prices.removeRange(start, start + quantity);
    if (prices.isEmpty) _prices.remove(itemId);
    notifyListeners();
    return true;
  }

  @override
  Future<void> flush() async {}
}