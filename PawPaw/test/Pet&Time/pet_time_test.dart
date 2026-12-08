import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/domain/models/Pet&Time/pet.dart';
import 'package:flutter_application_1/domain/use_cases/Pet&Time/advance_time_use_case.dart';
import 'package:flutter_application_1/domain/use_cases/Pet&Time/sleep_pet_use_case.dart';
import 'package:flutter_application_1/domain/use_cases/Pet&Time/play_pet_use_case.dart';
import 'package:flutter_application_1/domain/use_cases/Pet&Time/feed_pet_use_case.dart';
import 'package:flutter_application_1/domain/use_cases/Pet&Time/adopt_pet_use_case.dart';
import '../fakes/fake_pet_expedition_achievement.dart';
import '../shop&wallet/fake_repositories_shop_wallet.dart';

void main() {
  late FakePetRepository pets;
  late FakeClockRepository clock;
  late FakeWalletRepository wallet;
  late FakeInventoryRepository inventory;
  late FakeExpeditionRepository expeditions;
  late AdvanceTimeUseCase advance;
  late SleepPetUseCase sleep;
  late PlayPetUseCase play;
  late FeedPetUseCase feed;
  late AdoptPetUseCase adopt;

  setUp(() {
    pets = FakePetRepository([makePet()]);
    clock = FakeClockRepository(); wallet = FakeWalletRepository();
    inventory = FakeInventoryRepository(); expeditions = FakeExpeditionRepository();
    advance = AdvanceTimeUseCase(petRepository: pets, gameClockRepository: clock,
        expeditionRepository: expeditions, walletRepository: wallet);
    sleep = SleepPetUseCase(petRepository: pets, expeditionRepository: expeditions,
        advanceTimeUseCase: advance);
    play = PlayPetUseCase(petRepository: pets, walletRepository: wallet,
        inventoryRepository: inventory, expeditionRepository: expeditions);
    feed = FeedPetUseCase(petRepository: pets,inventoryRepository: inventory, expeditionRepository: expeditions);
    adopt = AdoptPetUseCase(petRepository: pets, walletRepository: wallet);
  });
  tearDown(() {
    pets.dispose(); clock.dispose(); wallet.dispose(); inventory.dispose(); expeditions.dispose();
  });

  test('TC-01: skip tiga jam', () async {
    for (var i = 0; i < 3; i++) { await advance.execute(hours: 1); }
    final p = (await pets.getPetById('p1'))!;
    expect(clock.hour, 3); expect(p.hunger, 50); expect(p.happiness, 65);
    expect(p.energy, 65); expect(p.age, 3); expect(p.status, PetStatus.hungry);
    expect(p.stage, PetStage.bayi);
  });
  test('TC-02: play pet bayi', () async {
    expect(await play.execute(petId: 'p1', currentHour: 0), isNull);
    final p = (await pets.getPetById('p1'))!;
    expect(p.happiness, 95); expect(p.energy, 70); expect(p.hunger, 25);
    expect(p.carePoints, 1); expect(wallet.balance, 103); expect(clock.hour, 0);
    expect(wallet.transactions.single.description, 'Main');
  });
  test('TC-03 (bagian A): feed lalu ditolak karena kenyang', () async {
    expect(await feed.execute(petId: 'p1', itemId: 'biskuit', gameDay: 1), isNull);
    expect(await feed.execute(petId: 'p1', itemId: 'biskuit', gameDay: 1), 'Masih kenyang');
    final p = (await pets.getPetById('p1'))!;
    expect(p.hunger, 5); expect(p.carePoints, 1); expect(inventory.count('biskuit'), 1);
    expect(clock.hour, 0);
  });
  test('TC-04: pet sakit tidak bisa bermain atau makan biskuit', () async {
    await pets.savePet(makePet(hunger: 75, happiness: 50, energy: 50));
    await advance.execute(hours: 1);
    expect(await play.execute(petId: 'p1', currentHour: 1), 'Sedang sakit');
    expect(await feed.execute(petId: 'p1', itemId: 'biskuit', gameDay: 1), 'Sedang sakit, beri Obat dulu');
    final p = (await pets.getPetById('p1'))!;
    expect(p.hunger, 85); expect(p.happiness, 45); expect(p.energy, 45);
    expect(inventory.count('biskuit'), 2); expect(wallet.transactions, isEmpty);
  });
  test('TC-05 (bagian A): obat menyembuhkan pet', () async {
    await pets.savePet(makePet(hunger: 85, happiness: 45, energy: 45));
    expect(inventory.addItem('obat', 1), isTrue);
    expect(await feed.execute(petId: 'p1', itemId: 'obat', gameDay: 1), isNull);
    final p = (await pets.getPetById('p1'))!;
    expect(p.hunger, 55); expect(p.happiness, 75); expect(p.status, PetStatus.hungry);
    expect(p.carePoints, 1); expect(inventory.count('obat'), 0);
  });
  test('TC-06: kabur setelah 24 jam sakit berturut-turut', () async {
    // Simulasikan pet yang telah sakit selama 23 jam.
    await pets.savePet(makePet(hunger: 80, sickHours: 23));
    final escaped = await advance.execute(hours: 1);
    expect(escaped, ['Paw']); expect(await pets.getPets(), isEmpty);
    expect(wallet.balance, 100); expect(inventory.count('biskuit'), 2);
  });
  test('TC-07 / TW-02: sleep Dragon tiga jam, pet lain tetap normal', () async {
    await clock.setCurrentHour(5);
    await pets.savePets([makePet(hunger: 30, happiness: 70, energy: 50),
      makePet(id: 'p2', name: 'Mimi')]);
    expect((await sleep.execute(petId: 'p1')).isSuccess, isTrue);
    final p1 = (await pets.getPetById('p1'))!;
    final p2 = (await pets.getPetById('p2'))!;
    expect(clock.hour, 8); expect(p1.hunger, 54); expect(p1.happiness, 70);
    expect(p1.energy, 100); expect(p1.age, 3);
    expect(p2.hunger, 50); expect(p2.happiness, 65); expect(p2.energy, 65); expect(p2.age, 3);
    expect(expeditions.finishedChecks, [6, 7, 8]);
  });
  test('TW-02: Energy dan Hunger bertambah tepat 25 dan 8 dalam satu jam', () async {
    await pets.savePet(makePet(hunger: 20, energy: 40));
    await advance.execute(hours: 1, sleepingPetId: 'p1');
    final p = (await pets.getPetById('p1'))!;
    expect(p.energy, 65); expect(p.hunger, 28); expect(p.happiness, 80);
  });
  test('TC-08: uang saku tercatat pada jam 24 saat sleep', () async {
    await clock.setCurrentHour(22); await pets.savePet(makePet(energy: 40));
    expect((await sleep.execute(petId: 'p1')).isSuccess, isTrue);
    expect(clock.hour, 25); expect(wallet.balance, 120);
    expect(wallet.transactions.single.hour, 24);
    expect(wallet.transactions.single.amount, 20);
    expect(wallet.transactions.single.description, 'Uang saku');
  });
  test('TC-09 (bagian A): tahap remaja dan dewasa', () async {
    await pets.savePet(makePet(age: 23)); await advance.execute(hours: 1);
    expect((await pets.getPetById('p1'))!.stage, PetStage.remaja);
    expect(await play.execute(petId: 'p1', currentHour: 1), isNull);
    expect(wallet.balance, 105);
    await pets.savePet(makePet(age: 72, carePoints: 29));
    expect(await feed.execute(petId: 'p1', itemId: 'biskuit', gameDay: 1), isNull);
    expect((await pets.getPetById('p1'))!.stage, PetStage.dewasa);
  });
  test('TC-10b: adopsi pet kedua seharga 150', () async {
    await pets.savePet(makePet(age: 24));
    wallet.recordTransaction(hour: 0, amount: 100, description: 'Setup');
    expect(await adopt.execute(name: 'Mimi', type: PetType.css, currentHour: 0), isNull);
    final newPet = (await pets.getPets()).singleWhere((p) => p.name == 'Mimi');
    expect(wallet.balance, 50); expect(newPet.hunger, 20);
    expect(newPet.happiness, 80); expect(newPet.energy, 80); expect(newPet.age, 0);
    expect((await pets.getPets()).length, 2);
  });
  test('FR-PET-08: adopsi gratis ketika tidak ada pet', () async {
    await pets.savePets([]);
    expect(await adopt.execute(name: 'Mimi', type: PetType.css, currentHour: 0), isNull);
    expect(wallet.balance, 100); expect(wallet.transactions, isEmpty);
    expect((await pets.getPets()).single.name, 'Mimi');
  });
  test('TC-16: vitamin hanya sekali per pet per hari', () async {
    await pets.savePet(makePet(energy: 30)); expect(inventory.addItem('vitamin', 2), isTrue);
    expect(await feed.execute(petId: 'p1', itemId: 'vitamin', gameDay: 1), isNull);
    expect(await feed.execute(petId: 'p1', itemId: 'vitamin', gameDay: 1), 'Sudah minum vitamin hari ini');
    final p = (await pets.getPetById('p1'))!;
    expect(p.energy, 70); expect(p.carePoints, 1); expect(inventory.count('vitamin'), 1);
  });
}
