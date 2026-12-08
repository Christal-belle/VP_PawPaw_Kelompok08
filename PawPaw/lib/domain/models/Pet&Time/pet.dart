enum PetStatus {
  sick,
  hungry,
  tired,
  healthy,
}

enum PetStage {
  bayi,
  remaja,
  dewasa,
}

enum PetType {
  java,
  css,
  python,
}

class Pet {
  final String id;
  final String name;

  final int hunger;
  final int happiness;
  final int energy;

  final int age;
  final int carePoints;
  final int sickHours;

  final PetType type;

  const Pet({
    required this.id,
    required this.name,
    required this.hunger,
    required this.happiness,
    required this.energy,
    required this.age,
    required this.carePoints,
    this.sickHours = 0,
    required this.type,
  });

  PetStatus get status {
    if (hunger >= 80 || happiness <= 10) {
      return PetStatus.sick;
    }

    if (hunger >= 50) {
      return PetStatus.hungry;
    }

    if (energy <= 20) {
      return PetStatus.tired;
    }

    return PetStatus.healthy;
  }

  PetStage get stage {
    if (age >= 72 && carePoints >= 30) {
      return PetStage.dewasa;
    }

    if (age >= 24) {
      return PetStage.remaja;
    }

    return PetStage.bayi;
  }

  Pet copyWith({
    String? id,
    String? name,
    int? hunger,
    int? happiness,
    int? energy,
    int? age,
    int? carePoints,
    int? sickHours,
    PetType? type,
  }) {
    return Pet(
      id: id ?? this.id,
      name: name ?? this.name,
      hunger: hunger ?? this.hunger,
      happiness: happiness ?? this.happiness,
      energy: energy ?? this.energy,
      age: age ?? this.age,
      carePoints: carePoints ?? this.carePoints,
      sickHours: sickHours ?? this.sickHours,
      type: type ?? this.type,
    );
  }
}
