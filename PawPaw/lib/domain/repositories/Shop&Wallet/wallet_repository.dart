import 'package:flutter/foundation.dart';
import '../../models/Shop&Wallet/wallet_transaction.dart';

abstract class WalletRepository implements Listenable {
  int get balance;

  List<WalletTransaction> get transactions;

  List<WalletTransaction> get recentTransactions;

  bool recordTransaction(
      {required int hour, required int amount, required String description});

  Future<void> flush();
}