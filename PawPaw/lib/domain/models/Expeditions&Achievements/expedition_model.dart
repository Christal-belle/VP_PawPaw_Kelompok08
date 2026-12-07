class Expedition {
  const Expedition({
    required this.petId,
    required this.destinationId,
    required this.startHour,
    required this.endHour,
  });

  final String petId;
  final String destinationId;
  final int startHour;
  final int endHour;

  Expedition copyWith({int? endHour}) => Expedition(
    petId: petId,
    destinationId: destinationId,
    startHour: startHour,
    endHour: endHour ?? this.endHour,
  );

  Map<String, dynamic> toJson() => {
    'petId': petId,
    'destinationId': destinationId,
    'startHour': startHour,
    'endHour': endHour,
  };

  factory Expedition.fromJson(Map<String, dynamic> json) => Expedition(
    petId: json['petId'] as String,
    destinationId: json['destinationId'] as String,
    startHour: json['startHour'] as int,
    endHour: json['endHour'] as int,
  );
}
