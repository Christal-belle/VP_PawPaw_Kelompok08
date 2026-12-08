import '../../models/Pet&Time/pet.dart';
import '../../repositories/Pet&Time/pet_repository.dart';
import '../../repositories/Expeditions&Achievements/expedition_repository.dart';
import 'advance_time_use_case.dart';

class SleepResult {
  final String? error;
  final List<String> escapedPetNames;

  const SleepResult({
    this.error,
    this.escapedPetNames = const [],
  });

  bool get isSuccess => error == null;
}

class SleepPetUseCase {
  final PetRepository _petRepository;
  final ExpeditionRepository _expeditionRepository;
  final AdvanceTimeUseCase _advanceTimeUseCase;

  SleepPetUseCase({
    required PetRepository petRepository,
    required ExpeditionRepository expeditionRepository,
    required AdvanceTimeUseCase advanceTimeUseCase,
  })  : _petRepository = petRepository,
        _expeditionRepository = expeditionRepository,
        _advanceTimeUseCase = advanceTimeUseCase;

  Future<SleepResult> execute({
    required String petId,
  }) async {
    final pet = await _petRepository.getPetById(petId);

    if (pet == null) {
      return const SleepResult(
        error: 'Peliharaan tidak ditemukan',
      );
    }

    if (_expeditionRepository.expeditionOf(petId) != null) {
      return const SleepResult(
        error: 'Sedang berekspedisi',
      );
    }

    if (pet.energy >= 90) {
      return const SleepResult(
        error: 'Belum mengantuk',
      );
    }

    final escapedPetNames = await _advanceTimeUseCase.execute(
      hours: 3,
      sleepingPetId: petId,
    );

    return SleepResult(
      escapedPetNames: escapedPetNames,
    );
  }
}