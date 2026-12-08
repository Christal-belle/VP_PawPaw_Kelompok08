import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/domain/use_cases/Expeditions&Achievements/start_expedition_use_case.dart';
import '../fakes/fake_pet_expedition_achievement.dart';
import '../shop&wallet/fake_repositories_shop_wallet.dart';

void main() {
  test('FR-EKS-02: pet lapar ditolak dengan pesan SRS', () async {
    final pets = FakePetRepository([makePet(age: 24, hunger: 60)]);
    final clock = FakeClockRepository(); final expeditions = FakeExpeditionRepository();
    addTearDown(pets.dispose); addTearDown(clock.dispose); addTearDown(expeditions.dispose);
    final start = StartExpeditionUseCase(pets: pets, expeditions: expeditions, clock: clock);
    await expectLater(start(petId: 'p1', destination: taman), throwsA(isA<ExpeditionRejected>()
        .having((e) => e.message, 'message', 'Peliharaan harus sehat dulu')));
    expect(expeditions.running, isEmpty);
  });
}
