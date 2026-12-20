import 'package:flutter/material.dart';

enum ExerciseType { seatedArmRaise, seatedKneeExtension, generalMovement }

class ExerciseModel {
  final String id;
  final String name;
  final String subtitle;
  final String description;
  final List<String> instructions;
  final int durationMinutes;
  final int defaultSets;
  final int defaultReps;
  final ExerciseType type;
  final IconData icon;
  final String targetJointAngle;
  final List<String> coachingCues;

  const ExerciseModel({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.description,
    required this.instructions,
    this.durationMinutes = 5,
    this.defaultSets = 3,
    this.defaultReps = 10,
    required this.type,
    required this.icon,
    this.targetJointAngle = '90° - 120°',
    this.coachingCues = const [
      'Keep your back straight and shoulders relaxed.',
      'Breathe steadily as you perform the movement.',
      'Hold gently at the peak for 2 seconds.',
      'Smooth and controlled movement is best.',
    ],
  });
}
