import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../lib/domain/models/Pet&Time/pet.dart';
import '../../lib/domain/models/Expeditions&Achievements/expedition_model.dart';
import '../../lib/domain/models/Expeditions&Achievements/pending_reward_model.dart';
import '../../lib/domain/repositories/Pet&Time/pet_repository.dart';
import '../../lib/domain/repositories/Pet&Time/game_clock_repository.dart';
import '../../lib/domain/repositories/Expeditions&Achievements/expedition_repository.dart';
import '../../lib/domain/repositories/Shop&Wallet/wallet_repository.dart';
import '../../lib/domain/use_cases/Pet&Time/advance_time_use_case.dart';

// --------------------------------------------------
// FAKE PET REPOSITORY
// --------------------------------------------------

class FakePetRepository extends ChangeNotifier
    implements PetRepository {
  List<Pet> storedPets;

  FakePetRepository(this.storedPets);

  @override
  Future<List<Pet>> getPets() async => List.of(storedPets);

  @override
  Future<Pet?> getPetById(String id) async {
    try {
      return storedPets.firstWhere((pet) => pet.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> savePets(List<Pet> pets) async {
    storedPets = List.of(pets);
    notifyListeners();
  }

  @override
  Future<void> savePet(Pet pet) async {
    final index = storedPets.indexWhere((p) => p.id == pet.id);

    if (index == -1) {
      storedPets.add(pet);
    } else {
      storedPets[index] = pet;
    }

    notifyListeners();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    return super.noSuchMethod(invocation);
  }
}

// --------------------------------------------------
// FAKE GAME CLOCK
// --------------------------------------------------

class FakeGameClockRepository extends ChangeNotifier
    implements GameClockRepository {
  int currentHour;

  FakeGameClockRepository(this.currentHour);

  @override
  Future<int> getCurrentHour() async => currentHour;

  @override
  Future<void> setCurrentHour(int hour) async {
    currentHour = hour;
    notifyListeners();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    return super.noSuchMethod(invocation);
  }
}

// --------------------------------------------------
// FAKE WALLET
// --------------------------------------------------

class FakeWalletRepository extends ChangeNotifier
    implements WalletRepository {
  int currentBalance = 100;

  @override
  int get balance => currentBalance;

  @override
  bool recordTransaction({
    required int hour,
    required int amount,
    required String description,
  }) {
    currentBalance += amount;
    notifyListeners();
    return true;
  }

  @override
  Future<void> flush() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) {
    return super.noSuchMethod(invocation);
  }
}

// --------------------------------------------------
// FAKE EXPEDITION REPOSITORY
// --------------------------------------------------

class FakeExpeditionRepository extends ChangeNotifier
    implements ExpeditionRepository {
  final Map<String, Expedition> expeditions = {};
  final List<PendingReward> rewards = [];

  @override
  Expedition? expeditionOf(String petId) => expeditions[petId];

  @override
  List<Expedition> get running => expeditions.values.toList();

  @override
  List<PendingReward> get pendingRewards => rewards;

  @override
  Future<List<PendingReward>> markFinished(int hour) async {
    final finished = expeditions.values
        .where((e) => e.endHour <= hour)
        .toList();

    for (final expedition in finished) {
      expeditions.remove(expedition.petId);
    }

    notifyListeners();
    return [];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    return super.noSuchMethod(invocation);
  }
}

// --------------------------------------------------
// TESTS
// --------------------------------------------------

void main() {
  late FakePetRepository petRepository;
  late FakeGameClockRepository clockRepository;
  late FakeWalletRepository walletRepository;
  late FakeExpeditionRepository expeditionRepository;
  late AdvanceTimeUseCase useCase;

  setUp(() {
    petRepository = FakePetRepository([]);
    clockRepository = FakeGameClockRepository(0);
    walletRepository = FakeWalletRepository();
    expeditionRepository = FakeExpeditionRepository();

    useCase = AdvanceTimeUseCase(
      petRepository: petRepository,
      gameClockRepository: clockRepository,
      expeditionRepository: expeditionRepository,
      walletRepository: walletRepository,
    );
  });

  // TEST 1: Sleep selama 3 jam

  test('Sleep memberikan efek Dragon dan memproses pet lain', () async {
    petRepository.storedPets = [
      const Pet(
        id: '1',
        name: 'Pet Tidur',
        hunger: 20,
        happiness: 80,
        energy: 50,
        age: 0,
        carePoints: 0,
        type: PetType.java,
      ),
      const Pet(
        id: '2',
        name: 'Pet Lain',
        hunger: 20,
        happiness: 80,
        energy: 80,
        age: 0,
        carePoints: 0,
        type: PetType.css,
      ),
    ];

    await useCase.execute(
      hours: 3,
      sleepingPetId: '1',
    );

    final sleepingPet =
        await petRepository.getPetById('1');
    final otherPet =
        await petRepository.getPetById('2');

    expect(clockRepository.currentHour, 3);

    expect(sleepingPet!.hunger, 44);
    expect(sleepingPet.energy, 100);
    expect(sleepingPet.happiness, 80);
    expect(sleepingPet.age, 3);

    expect(otherPet!.hunger, 50);
    expect(otherPet.energy, 65);
    expect(otherPet.happiness, 65);
    expect(otherPet.age, 3);
  });

  // TEST 2: Pet kabur setelah 24 jam sakit

  test('Pet kabur setelah 24 jam berturut-turut sakit', () async {
    petRepository.storedPets = [
      const Pet(
        id: '1',
        name: 'Pet Sakit',
        hunger: 80,
        happiness: 50,
        energy: 50,
        age: 0,
        carePoints: 0,
        sickHours: 23,
        type: PetType.java,
      ),
      const Pet(
        id: '2',
        name: 'Pet Sehat',
        hunger: 20,
        happiness: 80,
        energy: 80,
        age: 0,
        carePoints: 0,
        type: PetType.css,
      ),
    ];

    final escapedNames = await useCase.execute(hours: 1);

    expect(clockRepository.currentHour, 1);

    expect(escapedNames, contains('Pet Sakit'));
    expect(petRepository.storedPets.length, 1);
    expect(
      petRepository.storedPets.any((p) => p.id == '1'),
      false,
    );
    expect(
      petRepository.storedPets.any((p) => p.id == '2'),
      true,
    );
  });

  // TEST 3: Ekspedisi selesai pada jam terakhir

  test('Pet tetap mendapat Hunger ekspedisi pada jam terakhir', () async {
    petRepository.storedPets = [
      const Pet(
        id: '1',
        name: 'Pet Ekspedisi',
        hunger: 30,
        happiness: 80,
        energy: 50,
        age: 0,
        carePoints: 0,
        type: PetType.java,
      ),
    ];

    clockRepository.currentHour = 3;

    expeditionRepository.expeditions['1'] = Expedition(
      petId: '1',
      destinationId: 'destination1',
      destinationName: 'Hutan',
      startHour: 3,
      endHour: 4,
    );

    await useCase.execute(hours: 1);

    final pet = await petRepository.getPetById('1');

    expect(clockRepository.currentHour, 4);
    expect(pet!.hunger, 35);
    expect(pet.age, 1);
    expect(expeditionRepository.expeditions.containsKey('1'), false);
  });
}
