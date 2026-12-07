class Achievement {
  const Achievement({
    required this.id,
    required this.name,
    required this.reward,
    required this.unlockedAtHour,
  });

  final String id;
  final String name;
  final int reward;
  final int? unlockedAtHour;

  bool get isUnlocked => unlockedAtHour != null;

  Achievement copyWith({int? unlockedAtHour}) => Achievement(
    id: id,
    name: name,
    reward: reward,
    unlockedAtHour: unlockedAtHour ?? this.unlockedAtHour,
  );
}
