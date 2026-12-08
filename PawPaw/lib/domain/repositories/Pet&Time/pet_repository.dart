import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../models/Pet&Time/pet.dart';

class FeedEvent {
  final String petId;
  final String itemId;
  final bool wasSick;
  final bool isSickAfter;

  const FeedEvent({
    required this.petId,
    required this.itemId,
    required this.wasSick,
    required this.isSickAfter,
  });
}

abstract class PetRepository implements Listenable {
  Future<List<Pet>> getPets();

  Future<Pet?> getPetById(String id);

  Future<void> savePet(Pet pet);

  Future<void> savePets(List<Pet> pets);

  Future<void> deletePet(String id);

  Future<bool> hasGivenVitaminToday(String petId, int gameDay);

  Future<void> recordVitaminGiven(String petId, int gameDay);

  Stream<FeedEvent> get feedEvents;

  void publishFeedEvent(FeedEvent event);
}