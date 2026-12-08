import 'package:flutter/foundation.dart';

abstract class GameClockRepository implements Listenable {
  Future<int> getCurrentHour();

  Future<void> setCurrentHour(int hour);
}