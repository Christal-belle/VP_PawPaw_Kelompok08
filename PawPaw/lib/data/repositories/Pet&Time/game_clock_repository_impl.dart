
import 'package:flutter/foundation.dart';

import '../../../domain/repositories/Pet&Time/game_clock_repository.dart';
import '../../services/storage_service.dart';

class GameClockRepositoryImpl extends ChangeNotifier
    implements GameClockRepository {
  final StorageService _storageService;

  GameClockRepositoryImpl(this._storageService);

  static const String _hourKey = 'current_hour';

  @override
  Future<int> getCurrentHour() async {
    final hour = await _storageService.getInt(_hourKey);
    return hour ?? 0;
  }

  @override
  Future<void> setCurrentHour(int hour) async {
    await _storageService.setInt(_hourKey, hour);

    notifyListeners();
  }
}