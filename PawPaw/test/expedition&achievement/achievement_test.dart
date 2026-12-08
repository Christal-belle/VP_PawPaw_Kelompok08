import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/domain/achievement_definitions.dart';
import 'package:flutter_application_1/domain/achievement_tracker.dart';
import 'package:flutter_application_1/domain/models/Expeditions&Achievements/pending_reward_model.dart';
import 'package:flutter_application_1/domain/use_cases/Expeditions&Achievements/claim_reward_use_case.dart';
import 'package:flutter_application_1/domain/use_cases/Pet&Time/feed_pet_use_case.dart';
import '../fakes/fake_pet_expedition_achievement.dart';
import '../shop&wallet/fake_repositories_shop_wallet.dart';

// Beri event stream dan Future pada tracker kesempatan menyelesaikan tugasnya.
Future<void> settleEvents() => Future<void>.delayed(Duration.zero);

void main() {
  late FakePetRepository pets;
  late FakeClockRepository clock;
  late FakeExpeditionRepository expeditions;
  late FakeWalletRepository wallet;
  late FakeInventoryRepository inventory;
  late FakeAchievementRepository achievements;
  late AchievementTracker tracker;
  late FeedPetUseCase feed;
  setUp(() {
    pets = FakePetRepository([makePet()]); clock = FakeClockRepository(7);
    expeditions = FakeExpeditionRepository(); wallet = FakeWalletRepository();
    inventory = FakeInventoryRepository(); achievements = FakeAchievementRepository();
    feed = FeedPetUseCase(petRepository: pets, inventoryRepository: inventory, expeditionRepository: expeditions,);
    tracker = AchievementTracker(achievements: achievements, expeditions: expeditions,
        pets: pets, wallet: wallet, clock: clock)..start();
  });
  tearDown(() async {
    await settleEvents(); tracker.dispose(); achievements.dispose(); pets.dispose();
    clock.dispose(); expeditions.dispose(); wallet.dispose(); inventory.dispose();
  });
  test('TC-03: feed pertama membuka Sahabat Pertama sekali', () async {
    final event = achievements.unlocked.first;
    expect(await feed.execute(petId: 'p1', itemId: 'biskuit', gameDay: 1), isNull);
    await settleEvents();
    expect((await event).id, AchievementIds.sahabatPertama);
    expect(achievements.isUnlocked(AchievementIds.sahabatPertama), isTrue);
    expect(wallet.balance, 110); expect(wallet.transactions.single.hour, 7);
    expect(wallet.transactions.single.description, 'Pencapaian: Sahabat Pertama');
    await pets.savePet(makePet(hunger: 20));
    expect(await feed.execute(petId: 'p1', itemId: 'biskuit', gameDay: 1), isNull);
    await settleEvents(); expect(wallet.balance, 110); expect(wallet.transactions, hasLength(1));
  });
  test('TC-05: menyembuhkan pet membuka Dokter Hewan', () async {
    // Sahabat Pertama sudah terbuka pada sesi sebelumnya.
    await achievements.unlock(AchievementIds.sahabatPertama, 1);
    wallet.recordTransaction(hour: 1, amount: 10, description: 'Pencapaian: Sahabat Pertama');
    await pets.savePet(makePet(hunger: 85, happiness: 45));
    expect(inventory.addItem('obat', 1), isTrue);
    expect(await feed.execute(petId: 'p1', itemId: 'obat', gameDay: 1), isNull);
    await settleEvents();
    expect(achievements.isUnlocked(AchievementIds.dokterHewan), isTrue);
    expect(wallet.balance, 125); expect(wallet.transactions.last.amount, 15);
    expect(wallet.transactions.last.description, 'Pencapaian: Dokter Hewan');
  });
  test('TC-09: pet dewasa membuka Tumbuh Dewasa', () async {
    await pets.savePet(makePet(age: 72, carePoints: 29)); await settleEvents();
    expect(achievements.isUnlocked(AchievementIds.tumbuhDewasa), isFalse);
    expect(await feed.execute(petId: 'p1', itemId: 'biskuit', gameDay: 1), isNull);
    await settleEvents();
    expect(achievements.isUnlocked(AchievementIds.tumbuhDewasa), isTrue);
    expect(wallet.balance, 150); // +10 first feed, +40 adult.
    expect(wallet.transactions.where((t) => t.description == 'Pencapaian: Tumbuh Dewasa').single.amount, 40);
  });
  test('TC-10c: tiga pet membuka Keluarga Besar', () async {
    await pets.savePet(makePet(id: 'p2', name: 'Mimi')); await settleEvents();
    expect(achievements.isUnlocked(AchievementIds.keluargaBesar), isFalse);
    await pets.savePet(makePet(id: 'p3', name: 'Momo')); await settleEvents();
    expect(achievements.isUnlocked(AchievementIds.keluargaBesar), isTrue);
    expect(wallet.balance, 150); expect(wallet.transactions.single.amount, 50);
  });
  test('TC-21: klaim ketiga membuka Penjelajah', () async {
    final claim = ClaimRewardUseCase(expeditions: expeditions, wallet: wallet,
        inventory: inventory, clock: clock);
    for (var i = 1; i <= 3; i++) {
      final id = 'r$i';
      expeditions.addPending(PendingReward(id: id, petId: 'p1', destinationId: 'taman', destinationName: 'Taman Kota'));
      await claim(id); await settleEvents();
      expect(achievements.isUnlocked(AchievementIds.penjelajah), i == 3);
    }
    expect(expeditions.claimedCount, 3); expect(wallet.balance, 190);
    expect(wallet.transactions.where((t) => t.description == 'Pencapaian: Penjelajah').single.amount, 30);
  });
  test('TC-22: Juragan tidak diberikan lagi saat saldo naik kembali', () async {
    wallet.recordTransaction(hour: 7, amount: 190, description: 'Setup'); await settleEvents();
    expect(achievements.isUnlocked(AchievementIds.juragan), isFalse);
    wallet.recordTransaction(hour: 7, amount: 10, description: 'Main'); await settleEvents();
    expect(wallet.balance, 320); expect(achievements.isUnlocked(AchievementIds.juragan), isTrue);
    wallet.recordTransaction(hour: 7, amount: -30, description: 'Beli'); await settleEvents();
    expect(wallet.balance, 290);
    wallet.recordTransaction(hour: 7, amount: 10, description: 'Jual'); await settleEvents();
    expect(wallet.balance, 300);
    expect(wallet.transactions.where((t) => t.description == 'Pencapaian: Juragan'), hasLength(1));
  });
}
