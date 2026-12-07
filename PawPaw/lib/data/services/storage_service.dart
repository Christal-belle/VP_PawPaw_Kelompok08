import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  Future<SharedPreferences> get _storage async {
    return SharedPreferences.getInstance();
  }

  Future<String?> getString(String key) async {
    final storage = await _storage;
    return storage.getString(key);
  }

  Future<void> setString(String key, String value) async {
    final storage = await _storage;
    await storage.setString(key, value);
  }

  Future<void> remove(String key) async {
    final storage = await _storage;
    await storage.remove(key);
  }

  Future<int?> getInt(String key) async {
    final storage = await _storage;
    return storage.getInt(key);
  }

  Future<void> setInt(String key, int value) async {
    final storage = await _storage;
    await storage.setInt(key, value);
  }
}
