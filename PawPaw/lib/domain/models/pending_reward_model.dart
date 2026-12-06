class PendingReward {
  const PendingReward({
    required this.id,
    required this.petId,
    required this.destinationId,
    required this.destinationName,
  });

  final String id;
  final String petId;
  final String destinationId;
  final String destinationName;

  PendingReward copyWith({
    String? destinationId,
    String? destinationName,
    int? reward,
  }) => PendingReward(
    id: id,
    petId: petId,
    destinationId: destinationId ?? this.destinationId,
    destinationName: destinationName ?? this.destinationName,
  );

  factory PendingReward.fromJson(Map<String, dynamic> json) => PendingReward(
    id: json['id'] as String,
    petId: json['petId'] as String,
    destinationId: json['destinationId'] as String,
    destinationName: json['destinationName'] as String,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'petId': petId,
    'destinationId': destinationId,
    'destinationName': destinationName,
  };
}
