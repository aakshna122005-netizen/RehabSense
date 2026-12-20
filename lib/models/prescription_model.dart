class PrescriptionModel {
  final String id;
  final String patientId;
  final String exerciseId;
  final String exerciseName;
  final int sets;
  final int reps;
  final String frequency;
  final String movementRange;
  final String instructions;
  final String precautions;
  final String clinicianName;
  final DateTime startDate;
  final DateTime reviewDate;
  final bool isActive;

  const PrescriptionModel({
    required this.id,
    required this.patientId,
    required this.exerciseId,
    required this.exerciseName,
    required this.sets,
    required this.reps,
    this.frequency = 'Once daily',
    this.movementRange = 'Comfortable pain-free active range',
    required this.instructions,
    required this.precautions,
    this.clinicianName = 'Dr. Ananya Sharma, PT',
    required this.startDate,
    required this.reviewDate,
    this.isActive = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'patientId': patientId,
      'exerciseId': exerciseId,
      'exerciseName': exerciseName,
      'sets': sets,
      'reps': reps,
      'frequency': frequency,
      'movementRange': movementRange,
      'instructions': instructions,
      'precautions': precautions,
      'clinicianName': clinicianName,
      'startDate': startDate.toIso8601String(),
      'reviewDate': reviewDate.toIso8601String(),
      'isActive': isActive,
    };
  }
}
