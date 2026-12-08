import '../../repositories/Pet&Time/pet_repository.dart';
import '../../repositories/Pet&Time/game_clock_repository.dart';
import '../../repositories/Expeditions&Achievements/expedition_repository.dart';
import '../../models/Pet&Time/pet.dart';

class AdvanceTimeUseCase {
  final PetRepository _petRepository;
  final GameClockRepository _gameClockRepository;
  final ExpeditionRepository _expeditionRepository;

  AdvanceTimeUseCase({
    required PetRepository petRepository,
    required GameClockRepository gameClockRepository,
    required ExpeditionRepository expeditionRepository,
  })  : _petRepository = petRepository,
        _gameClockRepository = gameClockRepository,
        _expeditionRepository = expeditionRepository;

  Future<List<String>> execute({
    required int hours,
    String? sleepingPetId,
  }) async {
    if (hours <= 0) {
      return [];
    }

    final pets = await _petRepository.getPets();
    var currentHour = await _gameClockRepository.getCurrentHour();

    final escapedPetNames = <String>[];

    for (var i = 0; i < hours; i++) {
      currentHour++;

      for (var petIndex = 0; petIndex < pets.length; petIndex++) {
        final pet = pets[petIndex];

        final isOnExpedition =
            _expeditionRepository.expeditionOf(pet.id) != null;

        var hunger = pet.hunger;
        var happiness = pet.happiness;
        var energy = pet.energy;

        if (isOnExpedition) {
          // Pet yang sedang expedition hanya mengalami kenaikan hunger.
          hunger += 5;
        } else if (pet.id == sleepingPetId) {
          // Efek khusus pet ketika tidur.
          hunger += 8;
          energy += 25;
        } else {
          // Efek normal ketika pet berada di rumah.
          hunger += 10;
          happiness -= 5;
          energy -= 5;
        }

        hunger = hunger.clamp(0, 100).toInt();
        happiness = happiness.clamp(0, 100).toInt();
        energy = energy.clamp(0, 100).toInt();

        final age = pet.age + 1;

        var updatedPet = pet.copyWith(
          hunger: hunger,
          happiness: happiness,
          energy: energy,
          age: age,
        );

        var sickHours = pet.sickHours;

        // Pet yang sedang expedition tidak dihitung dalam
        // aturan kabur karena sakit.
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

        pets[petIndex] = updatedPet;

        if (!isOnExpedition && sickHours >= 24) {
          escapedPetNames.add(updatedPet.name);
          pets.removeAt(petIndex);
          petIndex--;
        }
      }
    }

    await _petRepository.savePets(pets);
    await _gameClockRepository.setCurrentHour(currentHour);

    return escapedPetNames;
  }
}