class SessionRecord {
  final String sessionId;
  final String patientId;
  final String prescriptionId;
  final String exerciseId;
  final String exerciseName;
  final DateTime startTime;
  final DateTime endTime;
  final int elapsedSeconds;
  final int completedReps;
  final int prescribedReps;
  final int painRating; // 0 to 4
  final String trackingStatus;

  const SessionRecord({
    required this.sessionId,
    required this.patientId,
    required this.prescriptionId,
    required this.exerciseId,
    required this.exerciseName,
    required this.startTime,
    required this.endTime,
    required this.elapsedSeconds,
    required this.completedReps,
    required this.prescribedReps,
    required this.painRating,
    this.trackingStatus = 'Demo Mode (Manual confirmation)',
  });
}
