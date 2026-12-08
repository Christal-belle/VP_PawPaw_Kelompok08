import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/domain/models/Shop&Wallet/item_catalog.dart';
import 'package:flutter_application_1/domain/use_cases/Shop&Wallet/buy_item_use_case.dart';

import 'fake_repositories_shop_wallet.dart';

void main() {
  late FakeShopRepository shop;
  late FakeInventoryRepository inventory;
  late FakeWalletRepository wallet;
  late FakeClockRepository clock;
  late BuyItemUseCase buy;

  setUp(() {
    shop = FakeShopRepository();
    inventory = FakeInventoryRepository();
    wallet = FakeWalletRepository();
    clock = FakeClockRepository(7);
    buy = BuyItemUseCase(shop, inventory, wallet, clock);
  });

  tearDown(() {
    inventory.dispose();
    wallet.dispose();
  });

  test('TC-11 / TW-11: buy uses the displayed price', () async {
    final item = ItemCatalog.byId('biskuit').copyWith(price: 11);
    final result = await buy(item, 3);

    expect(result, isNull);
    expect(wallet.balance, 67);
    expect(inventory.count('biskuit'), 5);
    expect(wallet.transactions, hasLength(1));
    expect(wallet.transactions.single.amount, -33);
    expect(wallet.transactions.single.hour, 7);
    expect(wallet.transactions.single.description, 'Beli Biskuit ×3');
    expect(shop.purchaseCalls, 1);
    expect(shop.lastItemId, 'biskuit');
    expect(shop.lastQuantity, 3);
  });

  test('TC-12: full inventory rejects before calling server', () async {
    expect(inventory.addItem('biskuit', 7), isTrue);
    final result = await buy(ItemCatalog.byId('biskuit'), 2);

    expect(result, 'Tas penuh');
    expect(shop.purchaseCalls, 0);
    expect(inventory.totalItems, 9);
    expect(wallet.balance, 100);
    expect(wallet.transactions, isEmpty);
    expect(buy.inProgress, isFalse);
  });

  test('TC-13: server failure leaves state unchanged', () async {
    shop.failPurchase = true;
    final result = await buy(ItemCatalog.byId('ikan'), 1);

    expect(result, 'Toko sedang sibuk, coba lagi');
    expect(shop.purchaseCalls, 1);
    expect(wallet.balance, 100);
    expect(inventory.totalItems, 2);
    expect(inventory.count('ikan'), 0);
    expect(wallet.transactions, isEmpty);
    expect(buy.inProgress, isFalse);
  });

  test('TC-14: rejects both ways of exceeding the ball limit', () async {
    final ball = ItemCatalog.byId('bola');
    expect(await buy(ball, 2), 'Bola maksimal 1');
    expect(inventory.addItem('bola', 1), isTrue);
    expect(await buy(ball, 1), 'Bola maksimal 1');
    expect(shop.purchaseCalls, 0);
    expect(wallet.balance, 100);
    expect(wallet.transactions, isEmpty);
  });

  test('FR-TKO-03: insufficient coins checked before capacity', () async {
    expect(inventory.addItem('biskuit', 7), isTrue);
    final result = await buy(ItemCatalog.byId('obat'), 3);
    expect(result, 'Koin tidak cukup');
    expect(shop.purchaseCalls, 0);
    expect(wallet.balance, 100);
    expect(inventory.totalItems, 9);
    expect(wallet.transactions, isEmpty);
  });

  test('TC-26: three rapid calls create only one purchase', () async {
    final gate = Completer<void>();
    shop.purchaseGate = gate;
    final item = ItemCatalog.byId('biskuit').copyWith(price: 9);

    final first = buy(item, 1);
    final second = buy(item, 1);
    final third = buy(item, 1);
    final wasBusy = buy.inProgress;
    final callsWhileBusy = shop.purchaseCalls;
    gate.complete();
    await Future.wait([first, second, third]);

    expect(wasBusy, isTrue);
    expect(callsWhileBusy, 1);
    expect(shop.purchaseCalls, 1);
    expect(wallet.balance, 91);
    expect(inventory.count('biskuit'), 3);
    expect(wallet.transactions, hasLength(1));
    expect(buy.inProgress, isFalse);
  });
}