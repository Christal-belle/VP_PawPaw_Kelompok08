import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../domain/models/Expeditions&Achievements/achievement_model.dart';
import '../../../domain/repositories/Expeditions&Achievements/achievement_repository.dart';

class AchievementViewModel extends ChangeNotifier {
  AchievementViewModel({required AchievementRepository achievements})
    : _achievements = achievements {
    _achievements.addListener(notifyListeners);
  }

  final AchievementRepository _achievements;

  List<Achievement> get achievements => _achievements.all;

  Stream<Achievement> get unlocked => _achievements.unlocked;

  @override
  void dispose() {
    _achievements.removeListener(notifyListeners);
    super.dispose();
  }
}
