class Workout {
  final String id;
  final DateTime date;
  final String exerciseType;
  final Measurements measurements;
  final String? photoUrl;
  final String? notes;

  Workout({
    required this.id,
    required this.date,
    required this.exerciseType,
    required this.measurements,
    this.photoUrl,
    this.notes,
  });

  Workout copyWith({
    String? id,
    DateTime? date,
    String? exerciseType,
    Measurements? measurements,
    String? photoUrl,
    String? notes,
  }) {
    return Workout(
      id: id ?? this.id,
      date: date ?? this.date,
      exerciseType: exerciseType ?? this.exerciseType,
      measurements: measurements ?? this.measurements,
      photoUrl: photoUrl ?? this.photoUrl,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'exerciseType': exerciseType,
      'measurements': measurements.toMap(),
      'photoUrl': photoUrl,
      'notes': notes,
    };
  }

  factory Workout.fromMap(Map<String, dynamic> map) {
    return Workout(
      id: map['id'] ?? '',
      date: DateTime.parse(map['date']),
      exerciseType: map['exerciseType'] ?? '',
      measurements: Measurements.fromMap(map['measurements'] ?? {}),
      photoUrl: map['photoUrl'],
      notes: map['notes'],
    );
  }
}

class Measurements {
  final double? weight;
  final double? waist;
  final double? chest;
  final double? arms;
  final double? legs;

  Measurements({
    this.weight,
    this.waist,
    this.chest,
    this.arms,
    this.legs,
  });

  Measurements copyWith({
    double? weight,
    double? waist,
    double? chest,
    double? arms,
    double? legs,
  }) {
    return Measurements(
      weight: weight ?? this.weight,
      waist: waist ?? this.waist,
      chest: chest ?? this.chest,
      arms: arms ?? this.arms,
      legs: legs ?? this.legs,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'weight': weight,
      'waist': waist,
      'chest': chest,
      'arms': arms,
      'legs': legs,
    };
  }

  factory Measurements.fromMap(Map<String, dynamic> map) {
    return Measurements(
      weight: map['weight']?.toDouble(),
      waist: map['waist']?.toDouble(),
      chest: map['chest']?.toDouble(),
      arms: map['arms']?.toDouble(),
      legs: map['legs']?.toDouble(),
    );
  }
}
