import '../../domain/repositories/game_clock_repository.dart';
import '../services/storage_service.dart';

class GameClockRepositoryImpl implements GameClockRepository {
  final StorageService _storageService;

  GameClockRepositoryImpl(this._storageService);

  static const String _hourKey = 'current_hour';

  @override
  Future<int> getCurrentHour() async {
    return await _storageService.getInt(_hourKey) ?? 0;
  }

  @override
  Future<void> setCurrentHour(int hour) async {
    await _storageService.setInt(_hourKey, hour);
  }
}
