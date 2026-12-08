import '../../models/Pet&Time/pet.dart';
import '../../repositories/Pet&Time/pet_repository.dart';
import '../../repositories/Shop&Wallet/inventory_repository.dart';
import '../../repositories/Expeditions&Achievements/expedition_repository.dart';

class FeedPetUseCase {
  final PetRepository _petRepository;
  final InventoryRepository _inventoryRepository;
  final ExpeditionRepository _expeditionRepository;

  FeedPetUseCase({
    required PetRepository petRepository,
    required InventoryRepository inventoryRepository,
    required ExpeditionRepository expeditionRepository,
  })  : _petRepository = petRepository,
        _inventoryRepository = inventoryRepository,
        _expeditionRepository = expeditionRepository;

  static const String biskuitId = 'biskuit';
  static const String ikanBakarId = 'ikan';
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

    final pet = await _petRepository.getPetById(petId);

    if (pet == null) {
      return 'Peliharaan tidak ditemukan';
    }

    if (_expeditionRepository.expeditionOf(petId) != null) {
      return 'Sedang berekspedisi';
    }

    final quantity = _inventoryRepository.count(itemId);

    if (quantity <= 0) {
      return 'Barang habis';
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
      final alreadyGiven =
          await _petRepository.hasGivenVitaminToday(
        petId,
        gameDay,
      );

      if (alreadyGiven) {
        return 'Sudah minum vitamin hari ini';
      }
    }

    var hunger = pet.hunger;
    var happiness = pet.happiness;
    var energy = pet.energy;
    final carePoints = pet.carePoints + 1;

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

    final updatedPet = pet.copyWith(
      hunger: hunger,
      happiness: happiness,
      energy: energy,
      carePoints: carePoints,
    );

    final successfullyRemoved =
        _inventoryRepository.removeItem(itemId, 1);

    if (!successfullyRemoved) {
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

    _petRepository.publishFeedEvent(
      FeedEvent(
        petId: petId,
        itemId: itemId,
        wasSick: pet.status == PetStatus.sick,
        isSickAfter: updatedPet.status == PetStatus.sick,
      ),
    );

    return null;
  }
}