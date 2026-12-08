import '../../models/Pet&Time/pet.dart';
import '../../repositories/Pet&Time/pet_repository.dart';
import '../../repositories/Shop&Wallet/wallet_repository.dart';
import '../../repositories/Shop&Wallet/inventory_repository.dart';
import '../../repositories/Expeditions&Achievements/expedition_repository.dart';

class PlayPetUseCase {
  final PetRepository _petRepository;
  final WalletRepository _walletRepository;
  final InventoryRepository _inventoryRepository;
  final ExpeditionRepository _expeditionRepository;

  PlayPetUseCase({
    required PetRepository petRepository,
    required WalletRepository walletRepository,
    required InventoryRepository inventoryRepository,
    required ExpeditionRepository expeditionRepository,
  })  : _petRepository = petRepository,
        _walletRepository = walletRepository,
        _inventoryRepository = inventoryRepository,
        _expeditionRepository = expeditionRepository;

  static const String ballId = 'bola';

  Future<String?> execute({
    required String petId,
    required int currentHour,
  }) async {
    final pet = await _petRepository.getPetById(petId);

    if (pet == null) {
      return 'Peliharaan tidak ditemukan';
    }

    if (_expeditionRepository.expeditionOf(petId) != null) {
      return 'Sedang berekspedisi';
    }

    if (pet.status == PetStatus.sick) {
      return 'Sedang sakit';
    }

    if (pet.energy < 15) {
      return 'Terlalu lelah';
    }

    final ownsBall = _inventoryRepository.count(ballId) > 0;

    final coinsReward = switch (pet.stage) {
      PetStage.bayi => 3,
      PetStage.remaja => 5,
      PetStage.dewasa => 8,
    };

    final updatedPet = pet.copyWith(
      happiness: (pet.happiness + (ownsBall ? 25 : 15))
          .clamp(0, 100)
          .toInt(),
      energy: (pet.energy - 10).clamp(0, 100).toInt(),
      hunger: (pet.hunger + 5).clamp(0, 100).toInt(),
      carePoints: pet.carePoints + 1,
    );

    await _petRepository.savePet(updatedPet);

    final transactionRecorded = _walletRepository.recordTransaction(
      hour: currentHour,
      amount: coinsReward,
      description: 'Main',
    );

    if (!transactionRecorded) {
      return 'Gagal mencatat hadiah koin';
    }

    await _walletRepository.flush();

    return null;
  }
}