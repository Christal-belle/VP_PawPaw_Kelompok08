import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_application_1/domain/achievement_definitions.dart';
import 'package:flutter_application_1/domain/models/Pet&Time/pet.dart';
import 'package:flutter_application_1/domain/models/Expeditions&Achievements/achievement_model.dart';
import 'package:flutter_application_1/domain/models/Expeditions&Achievements/destination_model.dart';
import 'package:flutter_application_1/domain/models/Expeditions&Achievements/expedition_model.dart';
import 'package:flutter_application_1/domain/models/Expeditions&Achievements/pending_reward_model.dart';
import 'package:flutter_application_1/domain/models/Expeditions&Achievements/reward_result_model.dart';
import 'package:flutter_application_1/domain/repositories/Pet&Time/pet_repository.dart';
import 'package:flutter_application_1/domain/repositories/Expeditions&Achievements/expedition_repository.dart';
import 'package:flutter_application_1/domain/repositories/Expeditions&Achievements/achievement_repository.dart';

Pet makePet({String id = 'p1', String name = 'Paw', int hunger = 20,
  int happiness = 80, int energy = 80, int age = 0, int carePoints = 0,
  int sickHours = 0}) => Pet(id: id, name: name, hunger: hunger,
    happiness: happiness, energy: energy, age: age, carePoints: carePoints,
    sickHours: sickHours, type: PetType.java);

const taman = Destination(id: 'taman', name: 'Taman Kota', hours: 4,
  minEnergy: 40, energyCost: 30, minStage: PetStage.remaja,
  coinMin: 10, coinMax: 25);
const hutan = Destination(id: 'hutan', name: 'Hutan Bambu', hours: 8,
  minEnergy: 60, energyCost: 50, minStage: PetStage.dewasa,
  coinMin: 30, coinMax: 60);
const reward = PendingReward(id: 'r1', petId: 'p1', destinationId: 'taman',
  destinationName: 'Taman Kota');

class FakePetRepository extends ChangeNotifier implements PetRepository {
  FakePetRepository(Iterable<Pet> pets) : _pets = List.of(pets);
  List<Pet> _pets;
  final _vitamins = <String, int>{};
  final _feed = StreamController<FeedEvent>.broadcast();
  @override
  Future<List<Pet>> getPets() async => List.unmodifiable(_pets);
  @override
  Future<Pet?> getPetById(String id) async {
    for (final p in _pets) { if (p.id == id) return p; }
    return null;
  }
  @override
  Future<void> savePet(Pet pet) async {
    final i = _pets.indexWhere((p) => p.id == pet.id);
    if (i < 0) { _pets.add(pet); } else { _pets[i] = pet; }
    notifyListeners();
  }
  @override
  Future<void> savePets(List<Pet> pets) async {
    _pets = List.of(pets); notifyListeners();
  }
  @override
  Future<void> deletePet(String id) async {
    _pets.removeWhere((p) => p.id == id); notifyListeners();
  }
  @override
  Future<bool> hasGivenVitaminToday(String petId, int gameDay) async =>
      _vitamins[petId] == gameDay;
  @override
  Future<void> recordVitaminGiven(String petId, int gameDay) async {
    _vitamins[petId] = gameDay;
  }
  @override
  Stream<FeedEvent> get feedEvents => _feed.stream;
  @override
  void publishFeedEvent(FeedEvent event) => _feed.add(event);
  @override
  void dispose() { unawaited(_feed.close()); super.dispose(); }
}

class FakeExpeditionRepository extends ChangeNotifier implements ExpeditionRepository {
  final _running = <Expedition>[];
  final _pending = <PendingReward>[];
  final finishedChecks = <int>[];
  int _claimedCount = 0;
  int rewardCalls = 0;
  bool failReward = false;
  Completer<RewardResult>? rewardGate;
  RewardResult nextReward = const RewardResult(coins: 20, itemId: 'biskuit');
  @override
  List<Destination> get destinations => const [taman, hutan];
  @override
  List<Expedition> get running => List.unmodifiable(_running);
  @override
  List<PendingReward> get pendingRewards => List.unmodifiable(_pending);
  @override
  int get claimedCount => _claimedCount;
  @override
  Expedition? expeditionOf(String petId) {
    for (final e in _running) { if (e.petId == petId) return e; }
    return null;
  }
  @override
  Future<List<Destination>> loadDestinations() async => destinations;
  @override
  Future<RewardResult> fetchReward(String destinationId) async {
    rewardCalls++;
    if (failReward) throw Exception('reward_failed');
    final gate = rewardGate;
    if (gate != null) return gate.future;
    return nextReward;
  }
  @override
  Future<void> addExpedition(Expedition e) async { _running.add(e); notifyListeners(); }
  void addPending(PendingReward r) { _pending.add(r); notifyListeners(); }
  @override
  Future<List<PendingReward>> markFinished(int hour) async {
    finishedChecks.add(hour);
    final done = _running.where((e) => e.endHour <= hour).toList();
    final rewards = [for (final e in done) PendingReward(
      id: '${e.petId}_${e.destinationId}_${e.startHour}', petId: e.petId,
      destinationId: e.destinationId, destinationName: e.destinationName)];
    _running.removeWhere((e) => e.endHour <= hour);
    _pending.addAll(rewards);
    if (done.isNotEmpty) notifyListeners();
    return rewards;
  }
  @override
  Future<void> removePendingReward(String id) async {
    final before = _pending.length;
    _pending.removeWhere((r) => r.id == id);
    if (_pending.length != before) { _claimedCount++; notifyListeners(); }
  }
}

class FakeAchievementRepository extends ChangeNotifier implements AchievementRepository {
  final _all = List<Achievement>.of(AchievementDefinitions.all);
  final _events = StreamController<Achievement>.broadcast();
  @override
  List<Achievement> get all => List.unmodifiable(_all);
  @override
  Stream<Achievement> get unlocked => _events.stream;
  @override
  bool isUnlocked(String id) => _all.firstWhere((a) => a.id == id).isUnlocked;
  @override
  Future<bool> unlock(String id, int hour) async {
    final i = _all.indexWhere((a) => a.id == id);
    if (_all[i].isUnlocked) return false;
    _all[i] = _all[i].copyWith(unlockedAtHour: hour);
    notifyListeners(); _events.add(_all[i]); return true;
  }
  @override
  void dispose() { unawaited(_events.close()); super.dispose(); }
}
