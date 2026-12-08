import 'package:flutter/foundation.dart';

import '../../../domain/models/Expeditions&Achievements/destination_model.dart';
import '../../../domain/models/Expeditions&Achievements/expedition_model.dart';
import '../../../domain/models/Expeditions&Achievements/pending_reward_model.dart';
import '../../../domain/models/Pet&Time/pet.dart';
import '../../../domain/repositories/Expeditions&Achievements/expedition_repository.dart';
import '../../../domain/repositories/Pet&Time/game_clock_repository.dart';
import '../../../domain/repositories/Pet&Time/pet_repository.dart';
import '../../../domain/use_cases/Expeditions&Achievements/claim_reward_use_case.dart';
import '../../../domain/use_cases/Expeditions&Achievements/start_expedition_use_case.dart';

class ExpeditionViewModel extends ChangeNotifier {
  ExpeditionViewModel({
    required ExpeditionRepository expeditions,
    required PetRepository pets,
    required GameClockRepository clock,
    required StartExpeditionUseCase startExpedition,
    required ClaimRewardUseCase claimReward,
  }) : _expeditions = expeditions,
       _pets = pets,
       _clock = clock,
       _startExpedition = startExpedition,
       _claimReward = claimReward {
    _expeditions.addListener(_onSourceChanged);
    _pets.addListener(_onSourceChanged);
    _clock.addListener(_onSourceChanged);
    _refresh();
  }

  final ExpeditionRepository _expeditions;
  final PetRepository _pets;
  final GameClockRepository _clock;
  final StartExpeditionUseCase _startExpedition;
  final ClaimRewardUseCase _claimReward;

  List<Pet> _petList = [];
  int _hour = 0;
  String? _selectedPetId;

  bool _isLoading = false;
  String? _error;
  bool _isDeparting = false;
  final Set<String> _claimingIds = {};
  String? _message; // pesan SnackBar sekali tampil
  bool _disposed = false;

  // ---- State untuk View ----
  List<Destination> get destinations => _expeditions.destinations;
  List<Expedition> get running => _expeditions.running;
  List<PendingReward> get pendingRewards => _expeditions.pendingRewards;
  List<Pet> get pets => _petList;
  int get hour => _hour;
  String? get selectedPetId => _selectedPetId;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isDeparting => _isDeparting;
  bool isClaiming(String rewardId) => _claimingIds.contains(rewardId);
  String? get message => _message;

  int hoursLeft(Expedition e) => (e.endHour - _hour).clamp(0, 9999);

  void clearMessage() => _message = null;

  void selectPet(String petId) {
    _selectedPetId = petId;
    notifyListeners();
  }

  Future<void> loadDestinations() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _expeditions.loadDestinations();
    } on Exception {
      _error = 'Ekspedisi tidak bisa dimuat, coba lagi';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> depart(Destination destination) async {
    final petId = _selectedPetId;
    if (petId == null) {
      _message = 'Pilih peliharaan dulu';
      notifyListeners();
      return;
    }
    if (_isDeparting) return;
    _isDeparting = true;
    notifyListeners();
    try {
      await _startExpedition(petId: petId, destination: destination);
    } on ExpeditionRejected catch (e) {
      _message = e.message;
    } finally {
      _isDeparting = false;
      notifyListeners();
    }
  }

  Future<void> claim(String rewardId) async {
    if (_claimingIds.contains(rewardId)) return;
    _claimingIds.add(rewardId);
    notifyListeners();
    try {
      await _claimReward(rewardId);
    } on Exception {
      _message = 'Gagal mengambil hadiah, coba lagi';
    } finally {
      _claimingIds.remove(rewardId);
      notifyListeners();
    }
  }

  void _onSourceChanged() => _refresh();

  Future<void> _refresh() async {
    _hour = await _clock.getCurrentHour();
    _petList = await _pets.getPets();
    _selectedPetId ??= _petList.isNotEmpty ? _petList.first.id : null;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _expeditions.removeListener(_onSourceChanged);
    _pets.removeListener(_onSourceChanged);
    _clock.removeListener(_onSourceChanged);
    super.dispose();
  }
}
