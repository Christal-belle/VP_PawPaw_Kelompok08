import 'achievement_definitions.dart';
import '../repositories/Expeditions&Achievements/achievement_repository.dart';
import '../repositories/Expeditions&Achievements/expedition_repository.dart';
import '../repositories/Pet&Time/pet_repository.dart';
import '../repositories/Shop&Wallet/Wallets/wallet_repository.dart';
import '../repositories/Pet&Time/GameClocks/game_clock_repository.dart';

//TODO: push ke main baru import package dari module a dan b

  AchievementTracker({
    required AchievementRepository achievements,
    required ExpeditionRepository expeditions,
    required PetRepository pets,
    required WalletRepository wallet,
    required GameClockRepository clock,
  }) : _achievements = achievements,
       _expeditions = expeditions,
       _pets = pets,
       _wallet = wallet,
       _clock = clock;

  final AchievementRepository _achievements;
  final ExpeditionRepository _expeditions;
  final PetRepository _pets;
  final WalletRepository _wallet;
  final GameClockRepository _clock;

  StreamSubscription<FeedEvent>? _feedSub;
  bool _running = false;
  bool _again = false;

  void start() {
    _pets.addListener(_evaluate);
    _wallet.addListener(_evaluate);
    _clock.addListener(_evaluate);
    _expeditions.addListener(_evaluate);
    _feedSub = _pets.feedEvent.listen(_onFeed);
  }

  void dispose() {
    _pets.removeListener(_evaluate);
    _wallet.removeListener(_evaluate);
    _clock.removeListener(_evaluate);
    _expeditions.removeListener(_evaluate);
    _feedSub?.cancel();
  }

  Future<void> _onFeed(FeedEvent event) async {
    await _grant(AchievementIds.sahabatPertama);
    if (event.itemId == 'obat' && event.wasSick && !event.isSickAfter) {
      await _grant(AchievementIds.dokterHewan);
    }
  }

  Future<void> _evaluate() async {
    if(_running) {
      _again = true;
      return;
    }
    _running = true;
    do {
      _again = false;
      if(_pets.pets.length >= 3) await _grant(AchievementIds.keluargaBesar);
      if(_pets.pets.any((p) => p.stage == PetStage.dewasa)) await _grant(AchievementIds.tumbuhDewasa);
      if (_wallet.balance >= 300) await _grant(AchievementIds.juragan);
      if (_expeditions.claimedCount >= 3) await _grant(AchievementIds.penjelajah);
    } while (_again);
    finally {
      _running = false;
    }
    _running = false;
  }

  Future<void> _grant(String id) async {
    final hour = _clock.hour;
    if (!await _achievements.unlock(id, hour)) return;
    final achievement = _achievements.all.firstWhere((a) => a.id == id);
    await _wallet.addTransaction(
      amount: achievement.reward,
      description: 'Pencapaian: "${achievement.name}"',
      hour: hour,
    );
  }
}
