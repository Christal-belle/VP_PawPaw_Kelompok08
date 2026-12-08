import '../../models/Expeditions&Achievements/expedition_model.dart';
import '../../models/Expeditions&Achievements/destination_model.dart';
import '../../models/Pet&Time/pet.dart';
import '../../repositories/Expeditions&Achievements/expedition_repository.dart';
import '../../repositories/Pet&Time/game_clock_repository.dart';
import '../../repositories/Pet&Time/pet_repository.dart';

class ExpeditionRejected implements Exception {
  const ExpeditionRejected(this.message);
  final String message;

  @override
  String toString() => message;
}

class StartExpeditionUseCase {
  StartExpeditionUseCase({
    required PetRepository pets,
    required ExpeditionRepository expeditions,
    required GameClockRepository clock,
  }) : _expeditions = expeditions,
       _clock = clock,
       _pets = pets;

  final PetRepository _pets;
  final ExpeditionRepository _expeditions;
  final GameClockRepository _clock;

  Future<void> call({
    required String petId,
    required Destination destination,
  }) async {
    final pet = await _pets.getPetById(petId);
    if (pet == null) {
      throw const ExpeditionRejected('Pet tidak ditemukan');
    }

    // (1) Sedang berekspedisi
    if (_expeditions.expeditionOf(petId) != null) {
      throw const ExpeditionRejected('Sedang berekspedisi');
    }

    // (2) Tahap terlalu rendah
    if (pet.stage.index < destination.minStage.index) {
      throw ExpeditionRejected(
        destination.minStage == PetStage.remaja
            ? 'Butuh tahap Remaja'
            : 'Butuh tahap Dewasa',
      );
    }

    // (3) Harus sehat
    if (pet.status == PetStatus.sick || pet.status == PetStatus.hungry) {
      throw const ExpeditionRejected('Peliharaan harus sehat dulu');
    }

    // (4) Energi kurang
    if (pet.energy < destination.minEnergy) {
      throw const ExpeditionRejected('Energi kurang');
    }

    final start = await _clock.getCurrentHour();
    await _pets.savePet(
      pet.copyWith(energy: pet.energy - destination.energyCost),
    );
    await _expeditions.addExpedition(
      Expedition(
        petId: petId,
        destinationId: destination.id,
        destinationName: destination.name,
        startHour: start,
        endHour: start + destination.hours,
      ),
    );
  }
}
