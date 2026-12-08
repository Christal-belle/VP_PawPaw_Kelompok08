import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../../domain/models/Shop&Wallet/shop_rules.dart';
import '../../../domain/models/Shop&Wallet/wallet_transaction.dart';
import '../../../domain/repositories/Shop&Wallet/wallet_repository.dart';
import '../../services/save_queue.dart';
import '../../services/storage_service.dart';

class WalletRepositoryImpl extends ChangeNotifier implements WalletRepository {
  WalletRepositoryImpl(StorageService storage) : _storage = storage, _queue = SaveQueue(storage, _key);
  static const _key = 'wallet_transactions';
  final StorageService _storage;
  final SaveQueue _queue;
  final List<WalletTransaction> _ledger = [];

  Future<void> restore() async {
    final raw = await _storage.getString(_key);
    _ledger.clear();
    if (raw != null) {
      _ledger.addAll((jsonDecode(raw) as List).map((e) => WalletTransaction.fromJson(Map<String, dynamic>.from(e as Map))));
    }
    notifyListeners();
  }
  @override
  int get balance => ShopRules.initialBalance + _ledger.fold(0, (sum, tx) => sum + tx.amount);
  @override
  List<WalletTransaction> get transactions => List.unmodifiable(_ledger);
  @override
  List<WalletTransaction> get recentTransactions => List.unmodifiable(_ledger.reversed.take(ShopRules.walletHistoryLimit));
  @override
  bool recordTransaction({required int hour, required int amount, required String description}) {
    if (balance + amount < 0) return false;
    _ledger.add(WalletTransaction(hour: hour, amount: amount, description: description));
    _queue.save(jsonEncode(_ledger.map((tx) => tx.toJson()).toList()));
    notifyListeners();
    return true;
  }
  @override
  Future<void> flush() => _queue.flush();
}