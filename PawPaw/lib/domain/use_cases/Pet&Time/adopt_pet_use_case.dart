import '../../models/Pet&Time/pet.dart';
import '../../repositories/Pet&Time/pet_repository.dart';
import '../../repositories/Shop&Wallet/wallet_repository.dart';

class AdoptPetUseCase {
  final PetRepository _petRepository;
  final WalletRepository _walletRepository;

  AdoptPetUseCase({
    required PetRepository petRepository,
    required WalletRepository walletRepository,
  })  : _petRepository = petRepository,
        _walletRepository = walletRepository;

  static const int adoptionCost = 150;
  static const int maxPets = 3;

  Future<String?> execute({
    required String name,
    required PetType type,
    required int currentHour,
  }) async {
    final trimmedName = name.trim();

    if (trimmedName.isEmpty || trimmedName.length > 12) {
      return 'Nama pet harus 1–12 karakter';
    }

    final pets = await _petRepository.getPets();

    final nameExists = pets.any(
      (pet) => pet.name.toLowerCase() == trimmedName.toLowerCase(),
    );

    if (nameExists) {
      return 'Nama pet sudah digunakan';
    }

    if (pets.length >= maxPets) {
      return 'Maksimal hanya 3 pet';
    }

    final isFreeAdoption = pets.isEmpty;

    if (!isFreeAdoption) {
      final hasEligiblePet = pets.any(
        (pet) =>
            pet.stage == PetStage.remaja ||
            pet.stage == PetStage.dewasa,
      );

      if (!hasEligiblePet) {
        return 'Butuh pet tahap Teen atau Adult untuk adopsi';
      }

      if (_walletRepository.balance < adoptionCost) {
        return 'Coins tidak cukup';
      }

      final transactionRecorded =
          _walletRepository.recordTransaction(
        hour: currentHour,
        amount: -adoptionCost,
        description: 'Adopsi pet: $trimmedName',
      );

      if (!transactionRecorded) {
        return 'Gagal melakukan pembayaran adopsi';
      }

      await _walletRepository.flush();
    }

    final newPet = Pet(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: trimmedName,
      type: type,
      hunger: 20,
      happiness: 80,
      energy: 80,
      age: 0,
      carePoints: 0,
    );

    await _petRepository.savePet(newPet);

    return null;
  }
}