import 'package:flutter/material.dart';

import 'models/exercise_model.dart';
import 'models/prescription_model.dart';
import 'theme.dart';
import 'screens/login_screen.dart';
import 'screens/activate_screen.dart';
import 'screens/welcome_screen.dart';
import 'screens/patient_home_screen.dart';
import 'screens/exercise_screen.dart';
import 'screens/camera_calibration_screen.dart';
import 'screens/session_complete_screen.dart';
import 'screens/profile_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RehabSense',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginScreen(),
        '/activate': (context) => const ActivateScreen(),
        '/welcome': (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map?;
          return WelcomeScreen(
            patientName: args?['displayName'] as String? ?? 'Alex',
          );
        },
        '/home': (context) => const PatientHomeScreen(),

        '/calibration': (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          if (args is PrescriptionModel) {
            return CameraCalibrationScreen(prescription: args);
          } else if (args is Map) {
            return CameraCalibrationScreen(
              prescription: args['prescription'] as PrescriptionModel?,
              exerciseName: args['exerciseName'] as String?,
            );
          }
          return CameraCalibrationScreen(
            exerciseName: args is String ? args : null,
          );
        },

        '/exercise': (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          if (args is Map) {
            return ExerciseScreen(
              prescription: args['prescription'] as PrescriptionModel?,
              exercise: args['exercise'] as ExerciseModel?,
              exerciseName: args['exerciseName'] as String?,
            );
          }
          return ExerciseScreen(exerciseName: args is String ? args : null);
        },

        '/session-complete': (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map?;
          return SessionCompleteScreen(
            exerciseName: (args?['exerciseName'] as String?) ?? 'Exercise',
            elapsedSeconds: (args?['elapsedSeconds'] as int?) ?? 0,
            completedReps: (args?['completedReps'] as int?) ?? 10,
            prescribedReps: (args?['prescribedReps'] as int?) ?? 10,
            sets: (args?['sets'] as int?) ?? 3,
            prescriptionId: args?['prescriptionId'] as String?,
          );
        },

        '/profile': (context) => const ProfileScreen(),
      },
    );
  }
}
