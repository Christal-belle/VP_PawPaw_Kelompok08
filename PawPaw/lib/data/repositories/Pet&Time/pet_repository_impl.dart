import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../../domain/models/Pet&Time/pet.dart';
import '../../../domain/repositories/Pet&Time/pet_repository.dart';
import '../../services/storage_service.dart';

class PetRepositoryImpl extends ChangeNotifier
    implements PetRepository {
  final StorageService _storageService;

  PetRepositoryImpl(this._storageService);

  static const String _petsKey = 'pets';
  static const String _vitaminRecordsKey = 'vitamin_records';

  final StreamController<FeedEvent> _feedEventController =
      StreamController<FeedEvent>.broadcast();

  @override
  Stream<FeedEvent> get feedEvents => _feedEventController.stream;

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
      'type': pet.type.name,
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
      type: PetType.values.firstWhere(
        (type) => type.name == json['type'],
        orElse: () => PetType.java,
      ),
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

    notifyListeners();
  }

  @override
  Future<void> deletePet(String id) async {
    final pets = await getPets();

    pets.removeWhere((pet) => pet.id == id);

    await savePets(pets);
  }

  @override
  Future<bool> hasGivenVitaminToday(
    String petId,
    int gameDay,
  ) async {
    final data = await _storageService.getString(
      _vitaminRecordsKey,
    );

    if (data == null) {
      return false;
    }

    final records = jsonDecode(data) as Map<String, dynamic>;

    final pets = List<String>.from(
      records[gameDay.toString()] ?? [],
    );

    return pets.contains(petId);
  }

  @override
  Future<void> recordVitaminGiven(
    String petId,
    int gameDay,
  ) async {
    final data = await _storageService.getString(
      _vitaminRecordsKey,
    );

    final Map<String, dynamic> records = data == null
        ? {}
        : jsonDecode(data) as Map<String, dynamic>;

    final dayKey = gameDay.toString();

    final pets = List<String>.from(records[dayKey] ?? []);

    if (!pets.contains(petId)) {
      pets.add(petId);
    }

    records[dayKey] = pets;

    await _storageService.setString(
      _vitaminRecordsKey,
      jsonEncode(records),
    );
  }

  @override
  void publishFeedEvent(FeedEvent event) {
    if (!_feedEventController.isClosed) {
      _feedEventController.add(event);
    }
  }

  @override
  void dispose() {
    _feedEventController.close();
    super.dispose();
  }
}