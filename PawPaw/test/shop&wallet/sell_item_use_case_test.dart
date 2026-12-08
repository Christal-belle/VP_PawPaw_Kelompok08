import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/domain/models/Shop&Wallet/item_catalog.dart';
import 'package:flutter_application_1/domain/use_cases/Shop&Wallet/buy_item_use_case.dart';
import 'package:flutter_application_1/domain/use_cases/Shop&Wallet/sell_item_use_case.dart';

import 'fake_repositories_shop_wallet.dart';

void main() {
  late FakeShopRepository shop;
  late FakeInventoryRepository inventory;
  late FakeWalletRepository wallet;
  late FakeClockRepository clock;
  late BuyItemUseCase buy;
  late SellItemUseCase sell;

  setUp(() {
    shop = FakeShopRepository();
    inventory = FakeInventoryRepository();
    wallet = FakeWalletRepository();
    clock = FakeClockRepository(12);
    buy = BuyItemUseCase(shop, inventory, wallet, clock);
    sell = SellItemUseCase(inventory, wallet, clock);
  });

  tearDown(() {
    inventory.dispose();
    wallet.dispose();
  });

  test('TC-15: sell one item for half the purchase price, rounded down', () async {
    expect(inventory.addItem('ikan', 1, purchasePrice: 25), isTrue);
    expect(await sell('ikan'), isNull);
    expect(await sell('biskuit'), isNull);
    expect(wallet.balance, 117);
    expect(inventory.count('ikan'), 0);
    expect(inventory.count('biskuit'), 1);
    expect(wallet.transactions.map((tx) => tx.amount), [12, 5]);
    expect(wallet.transactions.map((tx) => tx.description),
        ['Jual Ikan Bakar', 'Jual Biskuit']);
    expect(wallet.transactions.every((tx) => tx.hour == 12), isTrue);
    expect(shop.purchaseCalls, 0);
  });

  test('TW-11 / FR-TKO-04: resale uses actual purchase price (FIFO)', () async {
    final fish = ItemCatalog.byId('ikan');
    expect(await buy(fish.copyWith(price: 28), 1), isNull);
    expect(await buy(fish.copyWith(price: 23), 1), isNull);
    expect(wallet.balance, 49);

    expect(await sell('ikan'), isNull);
    expect(wallet.balance, 63);
    expect(inventory.count('ikan'), 1);
    expect(await sell('ikan'), isNull);
    expect(wallet.balance, 74);
    expect(inventory.count('ikan'), 0);
    expect(wallet.transactions.map((tx) => tx.amount), [-28, -23, 14, 11]);
    expect(shop.purchaseCalls, 2);
  });

  test('FR-TKO-04: selling an absent item changes nothing', () async {
    expect(await sell('ikan'), 'Barang habis');
    expect(wallet.balance, 100);
    expect(wallet.transactions, isEmpty);
    expect(inventory.totalItems, 2);
  });
}