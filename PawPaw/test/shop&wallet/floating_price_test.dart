import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/data/repositories/Shop&Wallet/shop_repository_impl.dart';
import 'package:flutter_application_1/data/services/shop_service.dart';
import 'package:flutter_application_1/domain/models/Shop&Wallet/shop_rules.dart';

void main() {
  test('TW-11: all prices change by +/- 10 percent, rounded', () {
    const expected = <int, List<int>>{
      10: [9, 11],
      25: [23, 28],
      40: [36, 44],
      35: [32, 39],
      30: [27, 33],
    };
    for (final entry in expected.entries) {
      expect(ShopRules.floatingPrice(entry.key, increase: false), entry.value[0]);
      expect(ShopRules.floatingPrice(entry.key, increase: true), entry.value[1]);
    }
  });

  test('TW-11: catalog draws new quotes on each successful load', () async {
    final repo = ShopRepositoryImpl(
      ShopService(failureRate: 0, random: Random(42)),
      random: Random(17),
    );
    final expectedRandom = Random(17);
    const expected = <String, List<int>>{
      'biskuit': [9, 11],
      'ikan': [23, 28],
      'obat': [36, 44],
      'vitamin': [32, 39],
      'bola': [27, 33],
    };
    for (var load = 0; load < 2; load++) {
      final catalog = await repo.fetchCatalog();
      expect(catalog.map((item) => item.id), expected.keys);
      for (final item in catalog) {
        final price = expected[item.id]![expectedRandom.nextBool() ? 1 : 0];
        expect(item.price, price, reason: 'Load $load: ${item.id}');
      }
    }
  });

  test('SVC-01: purchase failure is deterministic with failureRate 1', () async {
    final repo = ShopRepositoryImpl(
      ShopService(failureRate: 1, random: Random(42)),
      random: Random(17),
    );
    await expectLater(repo.purchase('ikan', 1),
        throwsA(isA<Exception>().having((e) => e.toString(), 'message',
            'Exception: shop_busy')));
  });
}