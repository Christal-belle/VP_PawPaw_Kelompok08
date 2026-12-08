import 'dart:math';
import 'data/services/storage_service.dart';
import 'data/services/shop_service.dart';
import 'data/services/expedition_service.dart';
import 'data/repositories/Pet&Time/pet_repository_impl.dart';
import 'data/repositories/Pet&Time/game_clock_repository_impl.dart';
import 'data/repositories/Shop&Wallet/shop_repository_impl.dart';
import 'data/repositories/Shop&Wallet/inventory_repository_impl.dart';
import 'data/repositories/Shop&Wallet/wallet_repository_impl.dart';
import 'data/repositories/Expeditions&Achievements/expedition_repository_impl.dart';
import 'data/repositories/Expeditions&Achievements/achievement_repository_impl.dart';
import 'domain/achievement_tracker.dart';
import 'domain/use_cases/Pet&Time/adopt_pet_use_case.dart';
import 'domain/use_cases/Pet&Time/advance_time_use_case.dart';
import 'domain/use_cases/Pet&Time/feed_pet_use_case.dart';
import 'domain/use_cases/Pet&Time/play_pet_use_case.dart';
import 'domain/use_cases/Pet&Time/sleep_pet_use_case.dart';
import 'domain/use_cases/Shop&Wallet/buy_item_use_case.dart';
import 'domain/use_cases/Shop&Wallet/sell_item_use_case.dart';
import 'domain/use_cases/Expeditions&Achievements/start_expedition_use_case.dart';
import 'domain/use_cases/Expeditions&Achievements/claim_reward_use_case.dart';
import 'UI/pets/pet_view_model.dart';
import 'UI/shop/shop_view_model.dart';
import 'UI/wallet/wallet_view_model.dart';
import 'UI/expedition/expedition_view_model.dart';
import 'UI/achievement/achievement_view_model.dart';
import 'UI/main/main_view_model.dart';

class AppDependencies {
  AppDependencies._({required this.pets, required this.clock,
    required this.inventory, required this.wallet, required this.expeditions,
    required this.achievements, required this.petViewModel, required this.shopViewModel,
    required this.walletViewModel, required this.expeditionViewModel,
    required this.achievementViewModel, required this.mainViewModel, required this.tracker});

  final PetRepositoryImpl pets;
  final GameClockRepositoryImpl clock;
  final InventoryRepositoryImpl inventory;
  final WalletRepositoryImpl wallet;
  final ExpeditionRepositoryImpl expeditions;
  final AchievementRepositoryImpl achievements;
  final PetViewModel petViewModel;
  final ShopViewModel shopViewModel;
  final WalletViewModel walletViewModel;
  final ExpeditionViewModel expeditionViewModel;
  final AchievementViewModel achievementViewModel;
  final MainViewModel mainViewModel;
  final AchievementTracker tracker;

  static Future<AppDependencies> create({double shopFailureRate = 0.1,
    double expeditionFailureRate = 0.1, int? seed}) async {
    final storage = StorageService();
    final pets = PetRepositoryImpl(storage);
    final clock = GameClockRepositoryImpl(storage);
    final inventory = InventoryRepositoryImpl(storage);
    final wallet = WalletRepositoryImpl(storage);
    final shop = ShopRepositoryImpl(
        ShopService(failureRate: shopFailureRate, random: Random(seed)), random: Random(seed));
    final expeditions = ExpeditionRepositoryImpl(
        ExpeditionService(failureRate: expeditionFailureRate, random: Random(seed)), storage);
    final achievements = AchievementRepositoryImpl(storage);

    await inventory.restore();
    await wallet.restore();
    await expeditions.load();
    await achievements.load();
    await pets.getPets();
    final initialHour = await clock.getCurrentHour();

    final advance = AdvanceTimeUseCase(petRepository: pets, gameClockRepository: clock,
        expeditionRepository: expeditions, walletRepository: wallet);
    final petVM = PetViewModel(pets: pets, clock: clock, inventory: inventory,
        wallet: wallet, expeditions: expeditions,
        adoptPet: AdoptPetUseCase(petRepository: pets, walletRepository: wallet),
        advanceTime: advance,
        feedPet: FeedPetUseCase(petRepository: pets, inventoryRepository: inventory,
            expeditionRepository: expeditions),
        playPet: PlayPetUseCase(petRepository: pets, walletRepository: wallet,
            inventoryRepository: inventory, expeditionRepository: expeditions),
        sleepPet: SleepPetUseCase(petRepository: pets, expeditionRepository: expeditions,
            advanceTimeUseCase: advance));
    final mainVM = MainViewModel(wallet, clock, achievements, initialHour: initialHour);
    final tracker = AchievementTracker(achievements: achievements, expeditions: expeditions,
        pets: pets, wallet: wallet, clock: clock)..start();

    return AppDependencies._(pets: pets, clock: clock, inventory: inventory, wallet: wallet,
        expeditions: expeditions, achievements: achievements, tracker: tracker,
        petViewModel: petVM, mainViewModel: mainVM,
        shopViewModel: ShopViewModel(shop, inventory, wallet,
            BuyItemUseCase(shop, inventory, wallet, clock), SellItemUseCase(inventory, wallet, clock)),
        walletViewModel: WalletViewModel(wallet, clock),
        expeditionViewModel: ExpeditionViewModel(expeditions: expeditions, pets: pets,
            clock: clock, startExpedition: StartExpeditionUseCase(pets: pets,
                expeditions: expeditions, clock: clock),
            claimReward: ClaimRewardUseCase(expeditions: expeditions, wallet: wallet,
                inventory: inventory, clock: clock)),
        achievementViewModel: AchievementViewModel(achievements: achievements));
  }

  void dispose() {
    tracker.dispose();
    mainViewModel.dispose();
    petViewModel.dispose();
    shopViewModel.dispose();
    walletViewModel.dispose();
    expeditionViewModel.dispose();
    achievementViewModel.dispose();
    achievements.dispose();
    expeditions.dispose();
    wallet.dispose();
    inventory.dispose();
    clock.dispose();
    pets.dispose();
  }
}