import '../../models/Shop&Wallet/item.dart';
import '../../models/Shop&Wallet/shop_rules.dart';
import '../../repositories/Pet&Time/game_clock_repository.dart';
import '../../repositories/Shop&Wallet/inventory_repository.dart';
import '../../repositories/Shop&Wallet/shop_repository.dart';
import '../../repositories/Shop&Wallet/wallet_repository.dart';

class BuyItemUseCase {
  BuyItemUseCase(this._shop, this._inventory, this._wallet, this._clock);
  final ShopRepository _shop;
  final InventoryRepository _inventory;
  final WalletRepository _wallet;
  final GameClockRepository _clock;
  bool _inProgress = false;
  bool get inProgress => _inProgress;

  String? validate(Item item, int quantity) {
    if (quantity < ShopRules.minQuantity || quantity > ShopRules.maxQuantity) {
      return 'Jumlah barang harus ${ShopRules.minQuantity}–${ShopRules.maxQuantity}';
    }
    if (item.id == 'bola' && (quantity > ShopRules.maxBalls || _inventory.count('bola') > 0)) {
      return 'Bola maksimal 1';
    }
    if (_wallet.balance < item.price * quantity) return 'Koin tidak cukup';
    if (_inventory.totalItems + quantity > ShopRules.capacity) return 'Tas penuh';
    return null;
  }

  Future<String?> call(Item item, int quantity) async {
    if (_inProgress) return null;
    final unitPrice = item.price;
    final total = unitPrice * quantity;
    final error = validate(item, quantity);
    if (error != null) return error;
    _inProgress = true;
    try {
      try {
        await _shop.purchase(item.id, quantity);
      } catch (_) {
        return 'Toko sedang sibuk, coba lagi';
      }
      final currentHour = await _clock.getCurrentHour();
      final changed = validate(item, quantity);
      if (changed != null) return changed;
      if (!_inventory.addItem(item.id, quantity, purchasePrice: unitPrice)) return 'Tas penuh';
      if (!_wallet.recordTransaction(hour: currentHour, amount: -total,
          description: 'Beli ${item.name} ×$quantity')) {
        _inventory.removeItem(item.id, quantity, newestFirst: true);
        return 'Koin tidak cukup';
      }
      await Future.wait([_wallet.flush(), _inventory.flush()]);
      return null;
    } finally {
      _inProgress = false;
    }
  }
}