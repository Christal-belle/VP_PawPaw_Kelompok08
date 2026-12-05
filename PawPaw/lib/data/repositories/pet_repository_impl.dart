import 'dart:convert';

import '../../domain/models/pet.dart';
import '../../domain/repositories/pet_repository.dart';
import '../services/storage_service.dart';

class PetRepositoryImpl implements PetRepository {
  final StorageService _storageService;

  PetRepositoryImpl(this._storageService);

  static const String _petsKey = 'pets';

  Map<String, dynamic> _petToJson(Pet pet) {
    return {
      'id': pet.id,
      'name': pet.name,
      'hunger': pet.hunger,
      'happiness': pet.happiness,
      'energy': pet.energy,
      'age': pet.age,
      'carePoints': pet.carePoints,
      'sickHours': pet.sickHours,
    };
  }

  Pet _petFromJson(Map<String, dynamic> json) {
    return Pet(
      id: json['id'],
      name: json['name'],
      hunger: json['hunger'],
      happiness: json['happiness'],
      energy: json['energy'],
      age: json['age'],
      carePoints: json['carePoints'],
      sickHours: json['sickHours'] ?? 0,
    );
  }

  @override
  Future<List<Pet>> getPets() async {
    final data = await _storageService.getString(_petsKey);

    if (data == null) {
      return [];
    }

    final List<dynamic> decoded = jsonDecode(data);

    return decoded
        .map((item) => _petFromJson(item))
        .toList();
  }

  @override
  Future<Pet?> getPetById(String id) async {
    final pets = await getPets();

    for (final pet in pets) {
      if (pet.id == id) {
        return pet;
      }
    }

    return null;
  }

  @override
  Future<void> savePet(Pet pet) async {
    final pets = await getPets();

    final index = pets.indexWhere((item) => item.id == pet.id);

    if (index == -1) {
      pets.add(pet);
    } else {
      pets[index] = pet;
    }

    await savePets(pets);
  }

  @override
  Future<void> savePets(List<Pet> pets) async {
    final data = jsonEncode(
      pets.map(_petToJson).toList(),
    );

    await _storageService.setString(_petsKey, data);
  }

  @override
  Future<void> deletePet(String id) async {
    final pets = await getPets();

    pets.removeWhere((pet) => pet.id == id);

    await savePets(pets);
  }
}
