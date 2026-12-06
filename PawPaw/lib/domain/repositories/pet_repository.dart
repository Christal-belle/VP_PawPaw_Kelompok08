import '../models/pet.dart';

abstract class PetRepository {
  Future<List<Pet>> getPets();

  Future<Pet?> getPetById(String id);

  Future<void> savePet(Pet pet);

  Future<void> savePets(List<Pet> pets);

  Future<void> deletePet(String id);

  Future<bool> hasGivenVitaminToday(String petId, int gameDay);

  Future<void> recordVitaminGiven(String petId, int gameDay);
}
