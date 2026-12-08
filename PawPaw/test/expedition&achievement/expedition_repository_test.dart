import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_application_1/data/services/storage_service.dart';
import 'package:flutter_application_1/data/services/expedition_service.dart';
import 'package:flutter_application_1/data/repositories/Expeditions&Achievements/expedition_repository_impl.dart';
import 'package:flutter_application_1/domain/models/Pet&Time/pet.dart';
import 'package:flutter_application_1/domain/use_cases/Pet&Time/advance_time_use_case.dart';
import 'package:flutter_application_1/domain/use_cases/Pet&Time/play_pet_use_case.dart';
import 'package:flutter_application_1/domain/use_cases/Expeditions&Achievements/start_expedition_use_case.dart';
import '../fakes/fake_pet_expedition_achievement.dart';
import '../shop&wallet/fake_repositories_shop_wallet.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test('FR-EKS-01: katalog server bisa dipetakan menjadi Destination', () async {
    final repo = ExpeditionRepositoryImpl(ExpeditionService(failureRate: 0, random: Random(42)), StorageService());
    addTearDown(repo.dispose);
    final list = await repo.loadDestinations();
    expect(list, hasLength(2)); expect(list.first.name, 'Taman Kota');
    expect(list.first.minStage, PetStage.remaja); expect(list.last.minStage, PetStage.dewasa);
  });
  test('NFR-TST-02: server gagal secara deterministik', () async {
    final repo = ExpeditionRepositoryImpl(ExpeditionService(failureRate: 1, random: Random(42)), StorageService());
    addTearDown(repo.dispose);
    await expectLater(repo.loadDestinations(), throwsA(isA<Exception>()));
    expect(repo.destinations, isEmpty);
  });
  test('TC-17: akhir ekspedisi tetap diproses, reward dibuat sekali dan tersimpan', () async {
    final storage = StorageService();
    final repo = ExpeditionRepositoryImpl(ExpeditionService(failureRate: 0, random: Random(42)), storage);
    final pets = FakePetRepository([makePet(age: 24, hunger: 30, energy: 50)]);
    final clock = FakeClockRepository(30); final wallet = FakeWalletRepository();
    final inventory = FakeInventoryRepository();
    addTearDown(repo.dispose); addTearDown(pets.dispose); addTearDown(clock.dispose);
    addTearDown(wallet.dispose); addTearDown(inventory.dispose);
    final start = StartExpeditionUseCase(pets: pets, expeditions: repo, clock: clock);
    final advance = AdvanceTimeUseCase(petRepository: pets, gameClockRepository: clock,
        expeditionRepository: repo, walletRepository: wallet);
    final play = PlayPetUseCase(petRepository: pets, walletRepository: wallet,
        inventoryRepository: inventory, expeditionRepository: repo);
    await start(petId: 'p1', destination: taman);
    expect(await play.execute(petId: 'p1', currentHour: 30), 'Sedang berekspedisi');
    await advance.execute(hours: 3);
    expect(repo.running, hasLength(1)); expect(repo.pendingRewards, isEmpty);
    // Simulasikan memuat ulang repository ekspedisi (bukan restart seluruh aplikasi).
    final restored = ExpeditionRepositoryImpl(ExpeditionService(failureRate: 0, random: Random(42)), storage);
    addTearDown(restored.dispose); await restored.load();
    expect(restored.running.single.endHour - clock.hour, 1);
    await advance.execute(hours: 1);
    final p = (await pets.getPetById('p1'))!;
    expect(clock.hour, 34); expect(p.hunger, 50); expect(p.energy, 20);
    expect(repo.running, isEmpty); expect(repo.pendingRewards, hasLength(1));
    await repo.markFinished(34); expect(repo.pendingRewards, hasLength(1));
    await restored.load(); expect(restored.running, isEmpty); expect(restored.pendingRewards, hasLength(1));
  });
}
