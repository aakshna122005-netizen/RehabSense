import 'package:flutter/material.dart';

import '../models/exercise_model.dart';
import '../models/prescription_model.dart';

/// Mock prescription repository clearly separated for development.
/// All records represent demonstration data for the offline rehabilitation prototype.
class PrescriptionRepository {
  static const bool isDemoData = true;

  static final List<ExerciseModel> availableExercises = [
    const ExerciseModel(
      id: 'ex_arm_raise',
      name: 'Seated arm raise',
      subtitle: 'Gentle upper-body elevation',
      description:
          'Controlled arm raising while seated upright with back supported.',
      instructions: [
        'Sit upright in a sturdy chair with feet flat on the floor.',
        'Keep shoulders relaxed and arms resting comfortably by your sides.',
        'Slowly raise your arms forward and upward within a pain-free range.',
        'Pause gently at the top for 2 seconds, then lower under control.',
      ],
      durationMinutes: 5,
      defaultSets: 3,
      defaultReps: 10,
      type: ExerciseType.seatedArmRaise,
      icon: Icons.accessibility_new_rounded,
      targetJointAngle: '120° Shoulder flexion',
      coachingCues: [
        'Keep your back straight and shoulders relaxed.',
        'Breathe steadily as you raise your arms.',
        'Hold the highest position comfortably for 2 seconds.',
        'Lower smoothly with controlled breathing.',
      ],
    ),
    const ExerciseModel(
      id: 'ex_knee_extension',
      name: 'Seated knee extension',
      subtitle: 'Controlled quadriceps extension',
      description: 'Seated knee straightening to strengthen knee extensors and mobility.',
      instructions: [
        'Sit upright in a stable chair with back firmly against the rest.',
        'Keep thigh resting firmly on the seat.',
        'Slowly straighten one knee until the leg is extended comfortably.',
        'Hold for 2 seconds, then slowly lower your foot back to the floor.',
      ],
      durationMinutes: 5,
      defaultSets: 3,
      defaultReps: 10,
      type: ExerciseType.seatedKneeExtension,
      icon: Icons.airline_seat_recline_normal_rounded,
      targetJointAngle: '170° Knee extension',
      coachingCues: [
        'Keep your thigh supported on the chair.',
        'Extend your knee smoothly without locking it.',
        'Pause at full comfortable extension.',
        'Return foot gently to the floor.',
      ],
    ),
  ];

  static final List<PrescriptionModel> _demoPrescriptions = [
    PrescriptionModel(
      id: 'rx_arm_01',
      patientId: 'RS-1022',
      exerciseId: 'ex_arm_raise',
      exerciseName: 'Seated arm raise',
      sets: 3,
      reps: 10,
      frequency: 'Once daily (Morning)',
      movementRange: 'Pain-free shoulder elevation (approx 90° - 120°)',
      instructions: 'Perform smoothly in a seated upright posture. Do not arch your lower back.',
      precautions: 'Avoid sudden movements. Stop immediately if anterior shoulder pinching occurs.',
      clinicianName: 'Dr. Ananya Sharma, PT',
      startDate: DateTime(2026, 10, 1),
      reviewDate: DateTime(2026, 11, 15),
      isActive: true,
    ),
    PrescriptionModel(
      id: 'rx_knee_02',
      patientId: 'RS-1022',
      exerciseId: 'ex_knee_extension',
      exerciseName: 'Seated knee extension',
      sets: 3,
      reps: 10,
      frequency: 'Once daily (Afternoon)',
      movementRange: 'Full comfortable active terminal knee extension',
      instructions: 'Maintain upright posture. Hold knee extension for 2 seconds at the peak.',
      precautions: 'Do not hyperextend or jerk the knee. Cease if joint swelling or acute pain is felt.',
      clinicianName: 'Dr. Ananya Sharma, PT',
      startDate: DateTime(2026, 10, 1),
      reviewDate: DateTime(2026, 11, 15),
      isActive: true,
    ),
  ];

  /// Retrieve today's active prescribed exercises.
  static Future<List<PrescriptionModel>> getTodayPrescriptions() async {
    // Simulated fast local async retrieval
    await Future.delayed(const Duration(milliseconds: 50));
    return _demoPrescriptions.where((rx) => rx.isActive).toList();
  }

  /// Check if active prescriptions exist for today.
  static Future<bool> hasActivePrescriptions() async {
    final list = await getTodayPrescriptions();
    return list.isNotEmpty;
  }

  /// Retrieve the exercise definition for a given prescription.
  static ExerciseModel? getExerciseForPrescription(PrescriptionModel rx) {
    try {
      return availableExercises.firstWhere((e) => e.id == rx.exerciseId);
    } catch (_) {
      try {
        return availableExercises.firstWhere((e) => e.name == rx.exerciseName);
      } catch (_) {
        return availableExercises.first;
      }
    }
  }

  /// Find exercise by id or name
  static ExerciseModel? findExercise(String idOrName) {
    try {
      return availableExercises.firstWhere(
        (e) =>
            e.id == idOrName || e.name.toLowerCase() == idOrName.toLowerCase(),
      );
    } catch (_) {
      return availableExercises.first;
    }
  }
}
