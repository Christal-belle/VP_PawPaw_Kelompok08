import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../domain/models/Shop&Wallet/shop_rules.dart';
import '../../domain/models/Shop&Wallet/wallet_transaction.dart';
import '../../domain/repositories/Shop&Wallet/wallet_repository.dart';
import '../../domain/repositories/Pet&Time/game_clock_repository.dart';

class WalletViewModel extends ChangeNotifier {
  WalletViewModel(this._wallet, this._clock) {
    _wallet.addListener(_onWalletChanged);
    _clock.addListener(_onClockChanged);
    unawaited(refreshHour());
  }

  final WalletRepository _wallet;
  final GameClockRepository _clock;

  int? _hour;
  bool _hourError = false;
  bool _disposed = false;
  int _hourRequest = 0;

  int get balance => _wallet.balance;
  int? get hour => _hour;
  bool get hourError => _hourError;

  int get historyLimit => ShopRules.walletHistoryLimit;

  List<WalletTransaction> get transactions =>
      _wallet.recentTransactions;

  void _onWalletChanged() {
    if (!_disposed) notifyListeners();
  }

  void _onClockChanged() {
    unawaited(refreshHour());
  }

  Future<void> refreshHour() async {
    if (_disposed) return;

    final request = ++_hourRequest;

    try {
      final value = await _clock.getCurrentHour();

      if (_disposed || request != _hourRequest) return;

      _hour = value;
      _hourError = false;
    } catch (_) {
      if (_disposed || request != _hourRequest) return;

      _hourError = true;
    }

    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _wallet.removeListener(_onWalletChanged);
    _clock.removeListener(_onClockChanged);
    super.dispose();
  }
}