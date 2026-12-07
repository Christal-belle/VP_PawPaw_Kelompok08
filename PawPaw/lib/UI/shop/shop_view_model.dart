import 'package:flutter/foundation.dart';
import '../../domain/models/Shop&Wallet/inventory_entry.dart';
import '../../domain/models/Shop&Wallet/item.dart';
import '../../domain/models/Shop&Wallet/shop_rules.dart';
import '../../domain/repositories/Shop&Wallet/inventory_repository.dart';
import '../../domain/repositories/Shop&Wallet/shop_repository.dart';
import '../../domain/repositories/Shop&Wallet/wallet_repository.dart';
import '../../domain/use_cases/Shop&Wallet/buy_item_use_case.dart';
import '../../domain/use_cases/Shop&Wallet/sell_item_use_case.dart';

class ShopViewModel extends ChangeNotifier {
  ShopViewModel(this._shop, this._inventory, this._wallet, this._buy, this._sell) {
    _inventory.addListener(_onDataChanged);
    _wallet.addListener(_onDataChanged);
  }

  final ShopRepository _shop;
  final InventoryRepository _inventory;
  final WalletRepository _wallet;
  final BuyItemUseCase _buy;
  final SellItemUseCase _sell;

  List<Item> _catalog = const [];
  final Map<String, int> _quantities = {};
  bool _reloadOnIdle = false;
  bool _loading = false;
  bool _buying = false;
  bool _selling = false;
  String? _catalogError;
  String? _message;
  Item? _retryItem;
  int? _retryQuantity;
  bool _disposed = false;

  List<Item> get catalog => _catalog;
  List<InventoryEntry> get inventory => _inventory.entries;
  int get totalItems => _inventory.totalItems;
  int get capacity => ShopRules.capacity;
  int get balance => _wallet.balance;
  bool get loading => _loading;
  bool get buying => _buying;
  bool get busy => _loading || _buying || _selling;
  String? get catalogError => _catalogError;
  String? get message => _message;
  bool get canRetryPurchase => _retryItem != null;

  int quantity(String id) => _quantities[id] ?? ShopRules.minQuantity;

  void setQuantity(String id, int value) {
    if (_disposed || busy || value < ShopRules.minQuantity ||
        value > ShopRules.maxQuantity) return;
    _quantities[id] = value;
    _onDataChanged();
  }

  void _onDataChanged() {
    if (!_disposed) notifyListeners();
  }

  Future<void> open() async {
    if (_disposed || _loading) return;
    if (_buying || _selling) {
      _reloadOnIdle = true;
      return;
    }
    await loadCatalog();
  }

  Future<void> loadCatalog() async {
    if (busy || _disposed) return;
    _loading = true;
    _catalogError = null;
    _retryItem = null;
    _retryQuantity = null;
    _catalog = const []; // Never sell a stale quote after a failed refresh.
    _onDataChanged();
    try {
      _catalog = List.unmodifiable(await _shop.fetchCatalog());
    } catch (_) {
      _catalogError = 'Toko tidak bisa dibuka, coba lagi';
    } finally {
      _loading = false;
      _onDataChanged();
    }
  }

  Future<String?> buy(Item item, [int? selectedQuantity]) async {
    if (_disposed || busy || _buy.inProgress) return null;
    final qty = selectedQuantity ?? quantity(item.id);
    _retryItem = null;
    _retryQuantity = null;
    _message = _buy.validate(item, qty);
    if (_message != null) {
      _onDataChanged();
      return _message; // no loading and no service on local rejection
    }
    _buying = true;
    _onDataChanged();
    try {
      _message = await _buy(item, qty);
      if (_message == 'Toko sedang sibuk, coba lagi') {
        _retryItem = item;
        _retryQuantity = qty;
      }
    } catch (_) {
      _message = 'Penyimpanan transaksi bermasalah, periksa dompet';
    } finally {
      _buying = false;
      _onDataChanged();
      if (_reloadOnIdle && !_disposed) {
        _reloadOnIdle = false;
        await loadCatalog();
      }
    }
    return _message;
  }

  Future<String?> retryPurchase() async {
    final item = _retryItem;
    return item == null ? null : await buy(item, _retryQuantity);
  }

  Future<String?> sell(String itemId) async {
    if (_disposed || busy) return null;
    _selling = true;
    _message = null;
    _retryItem = null;
    _retryQuantity = null;
    _onDataChanged();
    try {
      _message = await _sell(itemId);
    } catch (_) {
      _message = 'Penyimpanan transaksi bermasalah, periksa dompet';
    } finally {
      _selling = false;
      _onDataChanged();
      if (_reloadOnIdle && !_disposed) {
        _reloadOnIdle = false;
        await loadCatalog();
      }
    }
    return _message;
  }

  @override
  void dispose() {
    _disposed = true;
    _inventory.removeListener(_onDataChanged);
    _wallet.removeListener(_onDataChanged);
    super.dispose();
  }
}