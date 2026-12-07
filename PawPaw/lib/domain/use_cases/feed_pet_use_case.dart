import '../models/pet.dart';
import '../repositories/pet_repository.dart';
import '../repositories/inventory_repository.dart';

class FeedPetUseCase {
  final PetRepository _petRepository;
  final InventoryRepository _inventoryRepository;

  FeedPetUseCase({
    required this._petRepository,
    required this._inventoryRepository,
  });

  static const String biskuitId = 'biskuit';
  static const String ikanBakarId = 'ikan_bakar';
  static const String obatId = 'obat';
  static const String vitaminId = 'vitamin';

  Future<String?> execute({
    required String petId,
    required String itemId,
    required int gameDay,
  }) async {

    final validItemIds = [
      biskuitId,
      ikanBakarId,
      obatId,
      vitaminId,
    ];

    if (!validItemIds.contains(itemId)) {
      return 'Item tidak valid';
    }

    final quantity = _inventoryRepository.count(itemId);

    if (quantity <= 0) {
      return 'Barang habis';
    }

    final pet = await _petRepository.getPetById(petId);

    if (pet == null) {
      return 'Peliharaan tidak ditemukan';
    }

    if (pet.status == PetStatus.sick && itemId != obatId) {
      return 'Sedang sakit, beri Obat dulu';
    }

    if (pet.status != PetStatus.sick && itemId == obatId) {
      return 'Tidak sedang sakit';
    }

    final isFood =
        itemId == biskuitId || itemId == ikanBakarId;

    if (isFood && pet.hunger < 10) {
      return 'Masih kenyang';
    }

    if (itemId == vitaminId) {
      final sudahMinumVitamin =
          await _petRepository.hasGivenVitaminToday(
        petId,
        gameDay,
      );

      if (sudahMinumVitamin) {
        return 'Sudah minum vitamin hari ini';
      }
    }

    var hunger = pet.hunger;
    var happiness = pet.happiness;
    var energy = pet.energy;
    var carePoints = pet.carePoints;

    if (itemId == biskuitId) {
      hunger -= 15;
    } else if (itemId == ikanBakarId) {
      hunger -= 35;
    } else if (itemId == obatId) {
      hunger -= 30;
      happiness += 30;
    } else if (itemId == vitaminId) {
      energy += 40;
    }

    hunger = hunger.clamp(0, 100).toInt();
    happiness = happiness.clamp(0, 100).toInt();
    energy = energy.clamp(0, 100).toInt();

    carePoints += 1;

    final updatedPet = pet.copyWith(
      hunger: hunger,
      happiness: happiness,
      energy: energy,
      carePoints: carePoints,
    );

    final berhasilMengurangiStok =
      _inventoryRepository.removeItem(itemId, 1);

    if (!berhasilMengurangiStok) {
      return 'Gagal menggunakan item';
    }

    await _inventoryRepository.flush();

    await _petRepository.savePet(updatedPet);

    if (itemId == vitaminId) {
      await _petRepository.recordVitaminGiven(
        petId,
        gameDay,
      );
    }

    return null;
  }
}
