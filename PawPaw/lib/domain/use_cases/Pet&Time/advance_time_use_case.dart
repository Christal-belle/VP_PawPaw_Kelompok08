import '../repositories/pet_repository.dart';
import '../repositories/game_clock_repository.dart';
import '../models/pet.dart';

class AdvanceTimeUseCase {
  final PetRepository _petRepository;
  final GameClockRepository _gameClockRepository;

  AdvanceTimeUseCase({
  required this._petRepository,
  required this._gameClockRepository,
  });

  Future<List<String>> execute({
    required int hours,
    String? sleepingPetId,
  }) async {
    final pets = await _petRepository.getPets();

    var currentHour = await _gameClockRepository.getCurrentHour();

    final escapedPetNames = <String>[];

    for (var i = 0; i < hours; i++) {
      currentHour++;

      for (var petIndex = 0; petIndex < pets.length; petIndex++) {
        
        final pet = pets[petIndex];

        var hunger = pet.hunger;
        var happiness = pet.happiness;
        var energy = pet.energy;

        if (pet.id == sleepingPetId) {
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

        final age = pet.age + 1;

        var updatedPet = pet.copyWith(
          hunger: hunger,
          happiness: happiness,
          energy: energy,
          age: age,
        );

        var sickHours = pet.sickHours;

        if (updatedPet.status == PetStatus.sick) {
          sickHours++;
        } else {
          sickHours = 0;
        }

        updatedPet = updatedPet.copyWith(
          sickHours: sickHours,
        );

        pets[petIndex] = updatedPet;

        if (sickHours >= 24) {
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