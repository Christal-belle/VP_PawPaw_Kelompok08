import '../../repositories/Pet&Time/game_clock_repository.dart';
import '../../repositories/Shop&Wallet/inventory_repository.dart';
import '../../repositories/Shop&Wallet/wallet_repository.dart';

class SellItemUseCase {
  SellItemUseCase(this._inventory, this._wallet, this._clock);
  final InventoryRepository _inventory;
  final WalletRepository _wallet;
  final GameClockRepository _clock;

  Future<String?> call(String itemId) async {
    final currentHour = await _clock.getCurrentHour();
    if (_inventory.count(itemId) == 0) return 'Barang habis';
    final item = _inventory.entries.firstWhere((entry) => entry.item.id == itemId).item;
    if (!_inventory.removeItem(itemId, 1)) return 'Barang habis';
    _wallet.recordTransaction(hour: currentHour, amount: item.sellPrice,
        description: 'Jual ${item.name}');
    await Future.wait([_wallet.flush(), _inventory.flush()]);
    return null;
  }
}