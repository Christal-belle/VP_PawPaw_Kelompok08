import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/domain/models/Pet&Time/pet.dart';
import 'package:flutter_application_1/domain/use_cases/Pet&Time/adopt_pet_use_case.dart';
import '../fakes/fake_pet_expedition_achievement.dart';
import '../shop&wallet/fake_repositories_shop_wallet.dart';

void main() {
  test('TC-10a: pesan adopsi pet bayi harus sama dengan SRS', () async {
    final pets = FakePetRepository([makePet()]); final wallet = FakeWalletRepository();
    addTearDown(pets.dispose); addTearDown(wallet.dispose);
    final adopt = AdoptPetUseCase(petRepository: pets, walletRepository: wallet);
    expect(await adopt.execute(name: 'Mimi', type: PetType.css, currentHour: 0), 'Butuh peliharaan Remaja');
    expect(wallet.balance, 100);
  });
  test('TC-10c: pesan batas tiga pet harus sama dengan SRS', () async {
    final pets = FakePetRepository([makePet(age: 24), makePet(id: 'p2', name: 'Mimi'), makePet(id: 'p3', name: 'Momo')]);
    final wallet = FakeWalletRepository(); addTearDown(pets.dispose); addTearDown(wallet.dispose);
    final adopt = AdoptPetUseCase(petRepository: pets, walletRepository: wallet);
    expect(await adopt.execute(name: 'Pipi', type: PetType.css, currentHour: 0), 'Maksimal 3 peliharaan');
    expect((await pets.getPets()).length, 3);
  });
  test('FR-PET-07: pesan koin kurang harus sama dengan SRS', () async {
    final pets = FakePetRepository([makePet(age: 24)]); final wallet = FakeWalletRepository();
    addTearDown(pets.dispose); addTearDown(wallet.dispose);
    final adopt = AdoptPetUseCase(petRepository: pets, walletRepository: wallet);
    expect(await adopt.execute(name: 'Mimi', type: PetType.css, currentHour: 0), 'Koin tidak cukup');
    expect(wallet.balance, 100);
  });
  test('FR-PET-07: deskripsi transaksi adopsi harus sama dengan SRS', () async {
    final pets = FakePetRepository([makePet(age: 24)]); final wallet = FakeWalletRepository();
    addTearDown(pets.dispose); addTearDown(wallet.dispose);
    wallet.recordTransaction(hour: 0, amount: 100, description: 'Setup');
    final adopt = AdoptPetUseCase(petRepository: pets, walletRepository: wallet);
    expect(await adopt.execute(name: 'Mimi', type: PetType.css, currentHour: 0), isNull);
    expect(wallet.transactions.last.description, 'Adopsi Mimi');
  });
}
