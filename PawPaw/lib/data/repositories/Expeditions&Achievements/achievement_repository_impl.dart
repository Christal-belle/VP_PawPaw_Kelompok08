import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../domain/repositories/Expeditions&Achievements/achievement_repository.dart';
import '../../../domain/models/Expeditions&Achievements/achievement_model.dart';
import '../../../domain/achievement_definitions.dart';
import '../../../data/services/storage_service.dart';

class AchievementRepositoryImpl extends ChangeNotifier
    implements AchievementRepository {
  AchievementRepositoryImpl(this._storage);

  final StorageService _storage;
  static const _key = 'achievements';

  final _controller = StreamController<Achievement>.broadcast();
  List<Achievement> _all = List.of(AchievementDefinitions.all);

  /// Dipanggil sekali saat aplikasi mulai (konstruktor tidak bisa await).
  Future<void> load() async {
    final raw = await _storage.getString(_key);
    if (raw == null) return;
    final saved = (jsonDecode(raw) as Map<String, dynamic>).cast<String, int>();
    _all = [
      for (final a in AchievementDefinitions.all)
        a.copyWith(unlockedAtHour: saved[a.id]),
    ];
    notifyListeners();
  }

  @override
  List<Achievement> get all => List.unmodifiable(_all);

  @override
  Stream<Achievement> get unlocked => _controller.stream;

  @override
  bool isUnlocked(String id) => _all.firstWhere((a) => a.id == id).isUnlocked;

  @override
  Future<bool> unlock(String id, int hour) async {
    if (isUnlocked(id)) return false;
    final i = _all.indexWhere((a) => a.id == id);
    final updated = _all[i].copyWith(unlockedAtHour: hour);
    _all = [..._all]..[i] = updated; // sinkron, sebelum await apa pun
    notifyListeners();
    _controller.add(updated);
    await _save();
    return true;
  }

  Future<void> _save() => _storage.setString(
    _key,
    jsonEncode({
      for (final a in _all)
        if (a.isUnlocked) a.id: a.unlockedAtHour,
    }),
  );

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }
}
