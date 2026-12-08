import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../domain/models/Expeditions&Achievements/achievement_model.dart';
import '../../domain/repositories/Expeditions&Achievements/achievement_repository.dart';
import '../../domain/repositories/Pet&Time/game_clock_repository.dart';
import '../../domain/repositories/Shop&Wallet/wallet_repository.dart';

class MainViewModel extends ChangeNotifier {
  MainViewModel(this._wallet, this._clock, AchievementRepository achievements,
      {required int initialHour}) : _hour = initialHour {
    _wallet.addListener(_walletChanged);
    _clock.addListener(_clockChanged);
    _subscription = achievements.unlocked.listen(_onAchievement);
  }
  final WalletRepository _wallet;
  final GameClockRepository _clock;
  late final StreamSubscription<Achievement> _subscription;
  int _index = 0;
  int _hour;
  int _request = 0;
  bool _disposed = false;
  Achievement? _banner;
  Timer? _timer;
  int get index => _index;
  int get balance => _wallet.balance;
  int get hour => _hour;
  Achievement? get banner => _banner;

  void selectTab(int value) {
    if (value < 0 || value > 3 || value == _index) return;
    _index = value;
    notifyListeners();
  }
  void _walletChanged() { if (!_disposed) notifyListeners(); }
  void _clockChanged() { unawaited(_refreshHour()); }
  Future<void> _refreshHour() async {
    final request = ++_request;
    try {
      final value = await _clock.getCurrentHour();
      if (_disposed || request != _request) return;
      _hour = value;
      notifyListeners();
    } catch (error) { debugPrint('Jam gagal dimuat: $error'); }
  }
  void _onAchievement(Achievement value) {
    if (_disposed) return;
    _timer?.cancel();
    _banner = value;
    notifyListeners();
    _timer = Timer(const Duration(seconds: 4), dismissBanner);
  }
  void dismissBanner() {
    _timer?.cancel();
    if (_disposed || _banner == null) return;
    _banner = null;
    notifyListeners();
  }
  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    unawaited(_subscription.cancel());
    _wallet.removeListener(_walletChanged);
    _clock.removeListener(_clockChanged);
    super.dispose();
  }
}