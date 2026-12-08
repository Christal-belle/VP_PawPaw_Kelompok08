import 'package:flutter/foundation.dart';

import '../../domain/models/Pet&Time/pet.dart';
import '../../domain/repositories/Pet&Time/pet_repository.dart';
import '../../domain/repositories/Pet&Time/game_clock_repository.dart';
import '../../domain/repositories/Shop&Wallet/inventory_repository.dart';
import '../../domain/repositories/Shop&Wallet/wallet_repository.dart';
import '../../domain/repositories/Expeditions&Achievements/expedition_repository.dart';

import '../../domain/use_cases/Pet&Time/advance_time_use_case.dart';
import '../../domain/use_cases/Pet&Time/feed_pet_use_case.dart';
import '../../domain/use_cases/Pet&Time/adopt_pet_use_case.dart';
import '../../domain/use_cases/Pet&Time/play_pet_use_case.dart';
import '../../domain/use_cases/Pet&Time/sleep_pet_use_case.dart';

class PetViewModel extends ChangeNotifier {
  PetViewModel({
    required PetRepository pets,
    required GameClockRepository clock,
    required InventoryRepository inventory,
    required WalletRepository wallet,
    required ExpeditionRepository expeditions,
    required AdvanceTimeUseCase advanceTime,
    required FeedPetUseCase feedPet,
    required AdoptPetUseCase adoptPet,
    required PlayPetUseCase playPet,
    required SleepPetUseCase sleepPet,
  })  : _petsRepository = pets,
        _clockRepository = clock,
        _inventoryRepository = inventory,
        _walletRepository = wallet,
        _expeditionRepository = expeditions,
        _advanceTime = advanceTime,
        _feedPet = feedPet,
        _adoptPet = adoptPet,
        _playPet = playPet,
        _sleepPet = sleepPet {
    _petsRepository.addListener(_onSourceChanged);
    _clockRepository.addListener(_onSourceChanged);
    _inventoryRepository.addListener(_onSourceChanged);
    _walletRepository.addListener(_onSourceChanged);
    _expeditionRepository.addListener(_onSourceChanged);

    load();
  }

  final PetRepository _petsRepository;
  final GameClockRepository _clockRepository;
  final InventoryRepository _inventoryRepository;
  final WalletRepository _walletRepository;
  final ExpeditionRepository _expeditionRepository;

  final AdvanceTimeUseCase _advanceTime;
  final FeedPetUseCase _feedPet;
  final AdoptPetUseCase _adoptPet;
  final PlayPetUseCase _playPet;
  final SleepPetUseCase _sleepPet;

  List<Pet> _pets = [];

  int _currentHour = 0;
  String? _selectedPetId;

  bool _isLoading = false;
  bool _isProcessing = false;

  String? _error;
  String? _message;

  List<String> _escapedPetNames = [];

  bool _disposed = false;

  List<Pet> get pets => List.unmodifiable(_pets);

  int get currentHour => _currentHour;

  int get gameDay => (_currentHour ~/ 24) + 1;

  int get hourOfDay => _currentHour % 24;

  String? get selectedPetId => _selectedPetId;

  Pet? get selectedPet {
    if (_selectedPetId == null) return null;

    for (final pet in _pets) {
      if (pet.id == _selectedPetId) {
        return pet;
      }
    }

    return null;
  }

  bool get isLoading => _isLoading;

  bool get isProcessing => _isProcessing;

  String? get error => _error;

  String? get message => _message;

  List<String> get escapedPetNames =>
      List.unmodifiable(_escapedPetNames);

  int get coins => _walletRepository.balance;

  int get totalInventoryItems => _inventoryRepository.totalItems;

  int inventoryCount(String itemId) =>
      _inventoryRepository.count(itemId);

  bool get hasPets => _pets.isNotEmpty;

  bool get canAdopt => _pets.length < AdoptPetUseCase.maxPets;

  bool isOnExpedition(String petId) =>
      _expeditionRepository.expeditionOf(petId) != null;

  Future<void> load() async {
    if (_isLoading) return;

    _isLoading = true;
    _error = null;
    _notify();

    try {
      await _refresh();
    } catch (_) {
      _error = 'Gagal memuat data peliharaan';
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  Future<void> _refresh() async {
    final results = await Future.wait([
      _petsRepository.getPets(),
      _clockRepository.getCurrentHour(),
    ]);

    if (_disposed) return;

    _pets = results[0] as List<Pet>;
    _currentHour = results[1] as int;

    if (_selectedPetId != null &&
        !_pets.any((pet) => pet.id == _selectedPetId)) {
      _selectedPetId = null;
    }

    _selectedPetId ??=
        _pets.isNotEmpty ? _pets.first.id : null;

    _notify();
  }

  void _onSourceChanged() {
    _refresh().catchError((_) {
      if (_disposed) return;
      _error = 'Gagal memperbarui data peliharaan';
      _notify();
    });
  }

  void selectPet(String petId) {
    final exists = _pets.any((pet) => pet.id == petId);

    if (!exists) return;

    _selectedPetId = petId;
    _clearFeedback();
    _notify();
  }

  Future<void> skipTime() async {
    if (_isProcessing) return;

    await _runAction(() async {
      _escapedPetNames = await _advanceTime.execute(
        hours: 1,
      );

      if (_escapedPetNames.isNotEmpty) {
        _message =
            '${_escapedPetNames.join(', ')} kabur karena tidak dirawat';
      } else {
        _message = 'Waktu berhasil dimajukan 1 jam';
      }
    });
  }

  Future<void> feedPet({
    required String petId,
    required String itemId,
  }) async {
    if (_isProcessing) return;

    await _runAction(() async {
      final result = await _feedPet.execute(
        petId: petId,
        itemId: itemId,
        gameDay: gameDay,
      );

      if (result != null) {
        _message = result;
        return;
      }

      _message = 'Peliharaan berhasil dirawat';
    });
  }

  Future<void> adoptPet({
    required String name,
    required PetType type,
  }) async {
    if (_isProcessing) return;

    await _runAction(() async {
      final result = await _adoptPet.execute(
        name: name,
        type: type,
        currentHour: _currentHour,
      );

      if (result != null) {
        _message = result;
        return;
      }

      _message = 'Peliharaan berhasil diadopsi';
    });
  }

  Future<void> playPet(String petId) async {
    if (_isProcessing) return;

    await _runAction(() async {
      final result = await _playPet.execute(
        petId: petId,
        currentHour: _currentHour,
      );

      if (result != null) {
        _message = result;
        return;
      }

      _message = 'Berhasil bermain dengan peliharaan';
    });
  }

  Future<void> sleepPet(String petId) async {
    if (_isProcessing) return;

    await _runAction(() async {
      final result = await _sleepPet.execute(
        petId: petId,
      );

      if (!result.isSuccess) {
        _message = result.error;
        return;
      }

      _escapedPetNames = result.escapedPetNames;

      if (_escapedPetNames.isNotEmpty) {
        _message =
            '${_escapedPetNames.join(', ')} kabur karena tidak dirawat';
      } else {
        _message = 'Peliharaan selesai tidur selama 3 jam';
      }
    });
  }

  Future<void> _runAction(
    Future<void> Function() action,
  ) async {
    if (_isProcessing || _disposed) return;

    _isProcessing = true;
    _error = null;
    _message = null;
    _escapedPetNames = [];

    _notify();

    try {
      await action();
      await _refresh();
    } catch (_) {
      _error = 'Terjadi kesalahan. Silakan coba lagi.';
    } finally {
      _isProcessing = false;
      _notify();
    }
  }

  void clearMessage() {
    _message = null;
    _notify();
  }

  void clearError() {
    _error = null;
    _notify();
  }

  void _clearFeedback() {
    _message = null;
    _error = null;
    _escapedPetNames = [];
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;

    _petsRepository.removeListener(_onSourceChanged);
    _clockRepository.removeListener(_onSourceChanged);
    _inventoryRepository.removeListener(_onSourceChanged);
    _walletRepository.removeListener(_onSourceChanged);
    _expeditionRepository.removeListener(_onSourceChanged);

    super.dispose();
  }
}