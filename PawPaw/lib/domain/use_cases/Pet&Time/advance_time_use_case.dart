import '../../models/Pet&Time/pet.dart';
import '../../repositories/Pet&Time/pet_repository.dart';
import '../../repositories/Pet&Time/game_clock_repository.dart';
import '../../repositories/Expeditions&Achievements/expedition_repository.dart';
import '../../repositories/Shop&Wallet/wallet_repository.dart';

class AdvanceTimeUseCase {
  final PetRepository _petRepository;
  final GameClockRepository _gameClockRepository;
  final ExpeditionRepository _expeditionRepository;
  final WalletRepository _walletRepository;

  AdvanceTimeUseCase({
    required PetRepository petRepository,
    required GameClockRepository gameClockRepository,
    required ExpeditionRepository expeditionRepository,
    required WalletRepository walletRepository,
  })  : _petRepository = petRepository,
        _gameClockRepository = gameClockRepository,
        _expeditionRepository = expeditionRepository,
        _walletRepository = walletRepository;

  Future<List<String>> execute({
    required int hours,
    String? sleepingPetId,
  }) async {
    if (hours <= 0) {
      return [];
    }

    var currentHour = await _gameClockRepository.getCurrentHour();

    final escapedPetNames = <String>[];

    for (var i = 0; i < hours; i++) {
      currentHour++;

      final pets = await _petRepository.getPets();
      final updatedPets = <Pet>[];

      for (final pet in pets) {
        final isOnExpedition =
            _expeditionRepository.expeditionOf(pet.id) != null;

        var hunger = pet.hunger;
        var happiness = pet.happiness;
        var energy = pet.energy;

        if (isOnExpedition) {
          hunger += 5;
        } else if (pet.id == sleepingPetId) {
          hunger += 8;
          energy += 25;
        } else {
          hunger += 10;
          happiness -= 5;
          energy -= 5;
        }

        hunger = hunger.clamp(0, 100).toInt();
        happiness = happiness.clamp(0, 100).toInt();
        energy = energy.clamp(0, 100).toInt();

        var updatedPet = pet.copyWith(
          hunger: hunger,
          happiness: happiness,
          energy: energy,
          age: pet.age + 1,
        );

        var sickHours = pet.sickHours;

        if (!isOnExpedition) {
          if (updatedPet.status == PetStatus.sick) {
            sickHours++;
          } else {
            sickHours = 0;
          }
        }

        updatedPet = updatedPet.copyWith(
          sickHours: sickHours,
        );

        if (!isOnExpedition && sickHours >= 24) {
          escapedPetNames.add(updatedPet.name);
          continue;
        }

        updatedPets.add(updatedPet);
      }

      await _petRepository.savePets(updatedPets);

      await _gameClockRepository.setCurrentHour(currentHour);

      if (currentHour % 24 == 0) {
        final recorded = _walletRepository.recordTransaction(
          hour: currentHour,
          amount: 20,
          description: 'Uang saku',
        );

        if (!recorded) {
          throw StateError('Gagal mencatat uang saku');
        }

        await _walletRepository.flush();
      }

      await _expeditionRepository.markFinished(currentHour);
    }

    return escapedPetNames;
  }
}