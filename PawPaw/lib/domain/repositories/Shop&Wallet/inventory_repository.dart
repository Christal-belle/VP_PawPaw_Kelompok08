import 'package:flutter/foundation.dart';
import '../../models/Shop&Wallet/inventory_entry.dart';

abstract class InventoryRepository implements Listenable {
  List<InventoryEntry> get entries;
  int get totalItems;
  int count(String itemId);
  bool canAdd(String itemId, int quantity);
  bool addItem(String itemId, int quantity, {int? purchasePrice});
  bool removeItem(String itemId, int quantity, {bool newestFirst = false});
  Future<void> flush();
}