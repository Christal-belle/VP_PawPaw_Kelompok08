class Expedition {
  const Expedition({
    required this.petId,
    required this.destinationId,
    required this.destinationName,
    required this.startHour,
    required this.endHour,
  });

  final String petId;
  final String destinationId;
  final String destinationName;
  final int startHour;
  final int endHour;

  Expedition copyWith({int? endHour}) => Expedition(
    petId: petId,
    destinationId: destinationId,
    destinationName: destinationName,
    startHour: startHour,
    endHour: endHour ?? this.endHour,
  );

  Map<String, dynamic> toJson() => {
    'petId': petId,
    'destinationId': destinationId,
    'destinationName': destinationName,
    'startHour': startHour,
    'endHour': endHour,
  };

  factory Expedition.fromJson(Map<String, dynamic> json) => Expedition(
    petId: json['petId'] as String,
    destinationId: json['destinationId'] as String,
    destinationName: json['destinationName'] as String,
    startHour: json['startHour'] as int,
    endHour: json['endHour'] as int,
  );
}
