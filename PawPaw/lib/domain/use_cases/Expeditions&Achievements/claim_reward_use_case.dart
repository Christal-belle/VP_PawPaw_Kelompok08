import '../../models/Shop&Wallet/item_catalog.dart';
import '../../models/Expeditions&Achievements/pending_reward_model.dart';
import '../../repositories/Expeditions&Achievements/expedition_repository.dart';
import '../../repositories/Pet&Time/game_clock_repository.dart';
import '../../repositories/Shop&Wallet/inventory_repository.dart';
import '../../repositories/Shop&Wallet/wallet_repository.dart';

class ClaimOutcome {
  const ClaimOutcome({required this.coins, this.itemId, this.bagFull = false});
  final int coins;
  final String? itemId;
  final bool bagFull;
}

class ClaimRewardUseCase {
  ClaimRewardUseCase({
    required ExpeditionRepository expeditions,
    required WalletRepository wallet,
    required InventoryRepository inventory,
    required GameClockRepository clock,
  }) : _expeditions = expeditions,
       _wallet = wallet,
       _inventory = inventory,
       _clock = clock;

  final ExpeditionRepository _expeditions;
  final WalletRepository _wallet;
  final InventoryRepository _inventory;
  final GameClockRepository _clock;

  final Set<String> _claiming = {};

  Future<ClaimOutcome?> call(String rewardId) async {
    if (!_claiming.add(rewardId)) return null;
    try {
      PendingReward? reward;
      for (final r in _expeditions.pendingRewards) {
        if (r.id == rewardId) reward = r;
      }
      if (reward == null) return null;

      final result = await _expeditions.fetchReward(reward.destinationId);
      final hour = await _clock.getCurrentHour();

      _wallet.recordTransaction(
        hour: hour,
        amount: result.coins,
        description: 'Hadiah ekspedisi ${reward.destinationName}',
      );

      var bagFull = false;
      final itemId = result.itemId;
      if (itemId != null) {
        if (_inventory.canAdd(itemId, 1)) {
          _inventory.addItem(
            itemId,
            1,
            purchasePrice: ItemCatalog.byId(itemId).price,
          );
        } else {
          bagFull = true;
          _wallet.recordTransaction(
            hour: hour,
            amount: ItemCatalog.byId(itemId).sellPrice,
            description: 'Hadiah (tas penuh)',
          );
        }
      }

      await _expeditions.removePendingReward(rewardId);
      await Future.wait([_wallet.flush(), _inventory.flush()]);
      return ClaimOutcome(
        coins: result.coins,
        itemId: itemId,
        bagFull: bagFull,
      );
    } finally {
      _claiming.remove(rewardId);
    }
  }
}
