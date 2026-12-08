import 'package:flutter/foundation.dart';

import '../../../domain/models/Expeditions&Achievements/achievement_model.dart';

abstract class AchievementRepository implements Listenable {
  List<Achievement> get all;
  Stream<Achievement> get unlocked;
  bool isUnlocked(String id);
  Future<bool> unlock(String id, int hour);
}
