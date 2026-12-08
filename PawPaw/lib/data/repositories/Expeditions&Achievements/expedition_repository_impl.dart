import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../domain/models/Expeditions&Achievements/destination_model.dart';
import '../../../domain/models/Expeditions&Achievements/expedition_model.dart';
import '../../../domain/models/Expeditions&Achievements/pending_reward_model.dart';
import '../../../domain/models/Expeditions&Achievements/reward_result_model.dart';
import '../../services/expedition_service.dart';
import '../../services/storage_service.dart';
import '../../../domain/repositories/Expeditions&Achievements/expedition_repository.dart';

class ExpeditionRepositoryImpl extends ChangeNotifier
    implements ExpeditionRepository {
  ExpeditionRepositoryImpl(this._expeditionService, this._storageService);

  final ExpeditionService _expeditionService;
  final StorageService _storageService;

  static const _runningKey = 'expeditions_running';
  static const _pendingKey = 'expeditions_pending';
  static const _claimedKey = 'expeditions_claimed_count';

  List<Destination> _destinations = [];
  List<Expedition> _running = [];
  List<PendingReward> _pending = [];
  int _claimedCount = 0;

  Future<void> load() async {
    _running = _decodeList(
      await _storageService.getString(_runningKey),
      Expedition.fromJson,
    );

    _pending = _decodeList(
      await _storageService.getString(_pendingKey),
      PendingReward.fromJson,
    );

    _claimedCount = await _storageService.getInt(_claimedKey) ?? 0;
    notifyListeners();
  }

  @override
  List<Destination> get destinations => List.unmodifiable(_destinations);

  @override
  List<Expedition> get running => List.unmodifiable(_running);

  @override
  List<PendingReward> get pendingRewards => List.unmodifiable(_pending);

  @override
  int get claimedCount => _claimedCount;

  @override
  Expedition? expeditionOf(String petId) {
    for (final e in running) {
      if (e.petId == petId) {
        return e;
      }
    }
    return null;
  }

  @override
  Future<List<Destination>> loadDestinations() async {
    final raw = await _expeditionService.fetchDestinations();
    _destinations = raw.map(Destination.fromJson).toList();
    notifyListeners();
    return destinations;
  }

  @override
  Future<RewardResult> fetchReward(String destinationId) async {
    final raw = await _expeditionService.claimReward(destinationId);
    return RewardResult.fromMap(raw);
  }

  @override
  Future<List<PendingReward>> markFinished(int hour) async {
    final finished = _running.where((e) => e.endHour <= hour).toList();
    if (finished.isEmpty) return [];

    final rewards = [
      for (final e in finished)
        PendingReward(
          id: '${e.petId}_${e.destinationId}_${e.startHour}',
          petId: e.petId,
          destinationId: e.destinationId,
          destinationName: e.destinationName,
        ),
    ];

    _running = _running.where((e) => e.endHour > hour).toList();
    _pending = [..._pending, ...rewards];
    notifyListeners();
    await Future.wait([_saveRunning(), _savePending()]);
    return rewards;
  }

  @override
  Future<void> addExpedition(Expedition e) async {
    _running = [..._running, e];
    notifyListeners();
    await _saveRunning();
  }

  @override
  Future<void> removePendingReward(String id) async {
    if (!_pending.any((r) => r.id == id)) return;
    _pending = _pending.where((r) => r.id != id).toList();
    _claimedCount++;
    notifyListeners();
    await Future.wait([
      _savePending(),
      _storageService.setInt(_claimedKey, _claimedCount),
    ]);
  }

  Future<void> _saveRunning() => _storageService.setString(
    _runningKey,
    jsonEncode(_running.map((e) => e.toJson()).toList()),
  );

  Future<void> _savePending() => _storageService.setString(
    _pendingKey,
    jsonEncode(_pending.map((e) => e.toJson()).toList()),
  );

  List<T> _decodeList<T>(
    String? raw,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (raw == null) return [];
    return (jsonDecode(raw) as List)
        .map((e) => fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
