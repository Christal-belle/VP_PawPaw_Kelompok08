abstract class GameClockRepository {
  Future<int> getCurrentHour();

  Future<void> setCurrentHour(int hour);
}
