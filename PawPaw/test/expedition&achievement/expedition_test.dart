import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/domain/models/Expeditions&Achievements/reward_result_model.dart';
import 'package:flutter_application_1/domain/use_cases/Expeditions&Achievements/start_expedition_use_case.dart';
import 'package:flutter_application_1/domain/use_cases/Expeditions&Achievements/claim_reward_use_case.dart';

import '../fakes/fake_pet_expedition_achievement.dart';
import '../shop&wallet/fake_repositories_shop_wallet.dart';

Matcher rejected(String message) => throwsA(
  isA<ExpeditionRejected>().having((e) => e.message, 'message', message),
);

void main() {
  late FakePetRepository pets;
  late FakeClockRepository clock;
  late FakeExpeditionRepository expeditions;
  late FakeWalletRepository wallet;
  late FakeInventoryRepository inventory;
  late StartExpeditionUseCase start;
  late ClaimRewardUseCase claim;
  setUp(() {
    pets = FakePetRepository([makePet(age: 24, hunger: 30, energy: 50)]);
    clock = FakeClockRepository(30);
    expeditions = FakeExpeditionRepository();
    wallet = FakeWalletRepository();
    inventory = FakeInventoryRepository();
    start = StartExpeditionUseCase(
      pets: pets,
      expeditions: expeditions,
      clock: clock,
    );
    claim = ClaimRewardUseCase(
      expeditions: expeditions,
      wallet: wallet,
      inventory: inventory,
      clock: clock,
    );
  });
  tearDown(() {
    pets.dispose();
    clock.dispose();
    expeditions.dispose();
    wallet.dispose();
    inventory.dispose();
  });
  test(
    'TC-17: berangkat ke Taman Kota, biaya energi dan jam selesai',
    () async {
      await start(petId: 'p1', destination: taman);
      final p = (await pets.getPetById('p1'))!;
      final e = expeditions.running.single;
      expect(p.energy, 20);
      expect(p.hunger, 30);
      expect(e.startHour, 30);
      expect(e.endHour, 34);
      expect(e.destinationId, 'taman');
      expect(clock.hour, 30);
      expect(expeditions.rewardCalls, 0);
    },
  );
  test('TC-18a: bayi tidak bisa berangkat ke Taman Kota', () async {
    await pets.savePet(makePet());
    await expectLater(
      start(petId: 'p1', destination: taman),
      rejected('Butuh tahap Remaja'),
    );
    expect(expeditions.running, isEmpty);
    expect((await pets.getPetById('p1'))!.energy, 80);
  });
  test('TC-18b: remaja tidak bisa berangkat ke Hutan Bambu', () async {
    await expectLater(
      start(petId: 'p1', destination: hutan),
      rejected('Butuh tahap Dewasa'),
    );
    expect(expeditions.running, isEmpty);
  });
  test('TC-18c: energi dewasa tidak cukup untuk Hutan Bambu', () async {
    await pets.savePet(makePet(age: 72, carePoints: 30, energy: 55));
    await expectLater(
      start(petId: 'p1', destination: hutan),
      rejected('Energi kurang'),
    );
    expect(expeditions.running, isEmpty);
    expect((await pets.getPetById('p1'))!.energy, 55);
  });
  test('FR-EKS-03: satu pet hanya boleh satu ekspedisi', () async {
    await start(petId: 'p1', destination: taman);
    await expectLater(
      start(petId: 'p1', destination: taman),
      rejected('Sedang berekspedisi'),
    );
    expect(expeditions.running, hasLength(1));
    expect((await pets.getPetById('p1'))!.energy, 20);
  });
  test('FR-EKS-03: dua pet dapat berekspedisi bersamaan', () async {
    await pets.savePet(makePet(id: 'p2', name: 'Mimi', age: 24, energy: 60));
    await start(petId: 'p1', destination: taman);
    await start(petId: 'p2', destination: taman);
    expect(expeditions.running, hasLength(2));
    expect((await pets.getPetById('p2'))!.energy, 30);
  });
  test('TC-19a: klaim gagal, pending reward tetap ada', () async {
    expeditions.addPending(reward);
    expeditions.failReward = true;
    await expectLater(claim(reward.id), throwsA(isA<Exception>()));
    expect(expeditions.pendingRewards, hasLength(1));
    expect(wallet.balance, 100);
    expect(wallet.transactions, isEmpty);
    expect(inventory.count('biskuit'), 2);
    expect(expeditions.claimedCount, 0);
    // Coba lagi sesudah server pulih.
    expeditions.failReward = false;
    expect(await claim(reward.id), isNotNull);
    expect(wallet.balance, 120);
    expect(expeditions.pendingRewards, isEmpty);
  });
  test('TC-19b: klaim berhasil dan tercatat sekali', () async {
    expeditions.addPending(reward);
    final outcome = await claim(reward.id);
    expect(outcome!.coins, 20);
    expect(outcome.itemId, 'biskuit');
    expect(outcome.bagFull, isFalse);
    expect(wallet.balance, 120);
    expect(inventory.count('biskuit'), 3);
    expect(expeditions.pendingRewards, isEmpty);
    expect(expeditions.claimedCount, 1);
    expect(
      wallet.transactions.single.description,
      'Hadiah ekspedisi Taman Kota',
    );
    expect(wallet.transactions.single.hour, 30);
    expect(await claim(reward.id), isNull);
    expect(expeditions.rewardCalls, 1);
  });
  test(
    'TC-19: klik klaim berkali-kali ketika server masih memproses',
    () async {
      expeditions.addPending(reward);
      final gate = Completer<RewardResult>();
      expeditions.rewardGate = gate;
      final first = claim(reward.id);
      final duplicate = await claim(reward.id);
      expect(duplicate, isNull);
      expect(expeditions.rewardCalls, 1);
      gate.complete(const RewardResult(coins: 20, itemId: 'biskuit'));
      expect(await first, isNotNull);
      expect(wallet.transactions, hasLength(1));
      expect(wallet.balance, 120);
      expect(inventory.count('biskuit'), 3);
      expect(expeditions.claimedCount, 1);
    },
  );
  test('TC-20: inventory penuh, reward biskuit diganti 5 koin', () async {
    expect(inventory.addItem('biskuit', 8), isTrue);
    expeditions.addPending(reward);
    final outcome = await claim(reward.id);
    expect(outcome!.bagFull, isTrue);
    expect(inventory.totalItems, 10);
    expect(wallet.balance, 125);
    expect(wallet.transactions, hasLength(2));
    expect(wallet.transactions.last.amount, 5);
    expect(wallet.transactions.last.description, 'Hadiah (tas penuh)');
    expect(expeditions.pendingRewards, isEmpty);
  });
}
