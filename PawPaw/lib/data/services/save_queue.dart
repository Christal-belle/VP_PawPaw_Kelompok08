import 'storage_service.dart';

class SaveQueue {
  SaveQueue(this._storage, this._key);
  final StorageService _storage;
  final String _key;
  Future<void> _pending = Future.value();
  void save(String value) {
    _pending = _pending.then<void>((_) => _storage.setString(_key, value),
        onError: (Object error, StackTrace stack) => _storage.setString(_key, value));
    _pending.then<void>((_) {}, onError: (Object _, StackTrace __) {});
  }
  Future<void> flush() => _pending;
}