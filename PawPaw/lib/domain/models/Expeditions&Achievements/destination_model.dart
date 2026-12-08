import '../Pet&Time/pet.dart';

class Destination {
  const Destination({
    required this.id,
    required this.name,
    required this.hours,
    required this.minEnergy,
    required this.energyCost,
    required this.minStage,
    required this.coinMin,
    required this.coinMax,
  });

  final String id;
  final String name;
  final int hours;
  final int minEnergy;
  final int energyCost;
  final PetStage minStage;
  final int coinMin;
  final int coinMax;

  Destination copyWith({
    int? hours,
    int? minEnergy,
    int? energyCost,
    PetStage? minStage,
    int? coinMin,
    int? coinMax,
  }) => Destination(
    id: id,
    name: name,
    hours: hours ?? this.hours,
    minEnergy: minEnergy ?? this.minEnergy,
    energyCost: energyCost ?? this.energyCost,
    minStage: minStage ?? this.minStage,
    coinMin: coinMin ?? this.coinMin,
    coinMax: coinMax ?? this.coinMax,
  );

  factory Destination.fromJson(Map<String, dynamic> json) => Destination(
    id: json['id'] as String,
    name: json['name'] as String,
    hours: json['hours'] as int,
    minEnergy: json['minEnergy'] as int,
    energyCost: json['energyCost'] as int,
    minStage: PetStage.values.byName(
      json['minStage'] as String,
    ),
    coinMin: json['coinMin'] as int,
    coinMax: json['coinMax'] as int,
  );
}
