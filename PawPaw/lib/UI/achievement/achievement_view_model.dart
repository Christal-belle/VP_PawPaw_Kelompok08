import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../../../domain/models/Expeditions&Achievements/achievement_model.dart';
import '../../../domain/repositories/Expeditions&Achievements/achievement_repository.dart';

class AchievementViewModel extends ChangeNotifier {
  AchievementViewModel({
    required AchievementRepository achievements,
    this.bannerDuration = const Duration(seconds: 3),
  }) : _achievements = achievements {
    _achievements.addListener(notifyListeners);
    _sub = _achievements.unlocked.listen(_enqueue);
  }

  final AchievementRepository _achievements;
  final Duration bannerDuration;
  late final StreamSubscription<Achievement> _sub;

  final Queue<Achievement> _queue = Queue();
  Achievement? _current;
  Timer? _timer;

  List<Achievement> get achievements => _achievements.all;
  Achievement? get currentBanner => _current;

  void _enqueue(Achievement a) {
    _queue.add(a);
    if (_current == null) _showNext();
  }

  void _showNext() {
    _timer?.cancel();
    if (_queue.isEmpty) {
      _current = null;
      notifyListeners();
      return;
    }
    _current = _queue.removeFirst();
    notifyListeners();
    _timer = Timer(bannerDuration, dismissBanner);
  }

  void dismissBanner() {
    if (_current == null) return;
    _showNext();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _sub.cancel();
    _achievements.removeListener(notifyListeners);
    super.dispose();
  }
}
