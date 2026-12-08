import 'package:flutter/foundation.dart';

import '../../../domain/models/Expeditions&Achievements/destination_model.dart';
import '../../../domain/models/Expeditions&Achievements/expedition_model.dart';
import '../../../domain/models/Expeditions&Achievements/pending_reward_model.dart';
import '../../../domain/models/Expeditions&Achievements/reward_result_model.dart';

abstract class ExpeditionRepository implements Listenable {
  List<Destination> get destinations;
  List<Expedition> get running;
  List<PendingReward> get pendingRewards;
  int get claimedCount;

  Expedition? expeditionOf(String petId);

  Future<List<Destination>> loadDestinations();
  Future<RewardResult> fetchReward(String destinationId);
  Future<void> addExpedition(Expedition e);
  Future<List<PendingReward>> markFinished(int hour);
  Future<void> removePendingReward(String id);
}
