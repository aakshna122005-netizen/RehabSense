import 'dart:async';

import 'package:flutter/material.dart';

import '../models/exercise_model.dart';
import '../models/prescription_model.dart';
import '../repositories/prescription_repository.dart';
import '../services/voice_coach_service.dart';
import '../theme.dart';
import '../widgets/exercise_illustrations.dart';

class ExerciseScreen extends StatefulWidget {
  final PrescriptionModel? prescription;
  final ExerciseModel? exercise;
  final String? exerciseName;

  const ExerciseScreen({
    super.key,
    this.prescription,
    this.exercise,
    this.exerciseName,
  });

  @override
  State<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends State<ExerciseScreen> {
  late PrescriptionModel _prescription;
  late ExerciseModel _exercise;
  final VoiceCoachService _voiceCoach = VoiceCoachService();

  Timer? _timer;
  late int _remainingSeconds;

  bool _isRunning = false;
  bool _hasStarted = false;
  bool _isFinished = false;

  int _completedReps = 0;
  int _currentTipIndex = 0;

  int get _totalSeconds => _exercise.durationMinutes * 60;

  String get _formattedTime {
    final minutes = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  double get _progress {
    if (_totalSeconds == 0) return 0;
    return 1 - (_remainingSeconds / _totalSeconds);
  }

  @override
  void initState() {
    super.initState();
    _resolvePrescriptionAndExercise();
    _remainingSeconds = _totalSeconds;

    // Speak initial welcome cue
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) {
        _voiceCoach.speak(
          'Let\'s begin your ${_prescription.exerciseName}. Move smoothly and breathe gently.',
        );
      }
    });
  }

  void _resolvePrescriptionAndExercise() {
    if (widget.prescription != null) {
      _prescription = widget.prescription!;
      _exercise =
          widget.exercise ??
          PrescriptionRepository.getExerciseForPrescription(_prescription) ??
          PrescriptionRepository.availableExercises.first;
    } else {
      final name = widget.exerciseName ?? 'Seated arm raise';
      _exercise =
          PrescriptionRepository.findExercise(name) ??
          PrescriptionRepository.availableExercises.first;
      _prescription = PrescriptionModel(
        id: 'rx_demo_auto',
        patientId: 'RS-1022',
        exerciseId: _exercise.id,
        exerciseName: _exercise.name,
        sets: _exercise.defaultSets,
        reps: _exercise.defaultReps,
        instructions: _exercise.instructions.first,
        precautions: 'Maintain pain-free range of motion.',
        startDate: DateTime.now(),
        reviewDate: DateTime.now().add(const Duration(days: 30)),
      );
    }
  }

  void _startTimer() {
    if (_isFinished || _isRunning) return;

    setState(() {
      _isRunning = true;
      _hasStarted = true;
    });

    _voiceCoach.speak(
      _exercise.type == ExerciseType.seatedArmRaise
          ? 'Slowly raise your arm within your comfortable range.'
          : 'Slowly straighten your leg and hold gently.',
    );

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (_remainingSeconds <= 1) {
        timer.cancel();
        setState(() {
          _remainingSeconds = 0;
          _isRunning = false;
          _isFinished = true;
        });
        _voiceCoach.speak('Your session is complete. Wonderful effort!');
        _navigateToCompletion();
      } else {
        setState(() {
          _remainingSeconds--;

          // Cycle coaching tips every 8 seconds
          if (_remainingSeconds % 8 == 0) {
            _currentTipIndex =
                (_currentTipIndex + 1) % _exercise.coachingCues.length;
            _voiceCoach.speak(_exercise.coachingCues[_currentTipIndex]);
          }

          // Simulate rep progression smoothly up to prescribed target
          if (_remainingSeconds % 5 == 0 &&
              _completedReps < _prescription.reps) {
            _completedReps++;
          }
        });
      }
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
    });
    _voiceCoach.speak('Exercise paused. Take a rest if you need one.');
  }

  void _finishSession() {
    _timer?.cancel();
    _voiceCoach.speak('Session finished. Recording your progress.');
    _navigateToCompletion();
  }

  void _navigateToCompletion() {
    final elapsed = _totalSeconds - _remainingSeconds;
    Navigator.pushReplacementNamed(
      context,
      '/session-complete',
      arguments: {
        'exerciseName': _prescription.exerciseName,
        'prescriptionId': _prescription.id,
        'elapsedSeconds': elapsed > 0 ? elapsed : 20,
        'completedReps': _completedReps > 0 ? _completedReps : 10,
        'prescribedReps': _prescription.reps,
        'sets': _prescription.sets,
      },
    );
  }

  void _resetSession() {
    _timer?.cancel();
    setState(() {
      _remainingSeconds = _totalSeconds;
      _isRunning = false;
      _hasStarted = false;
      _isFinished = false;
      _completedReps = 0;
      _currentTipIndex = 0;
    });
  }

  void _incrementRepDemo() {
    setState(() {
      if (_completedReps < _prescription.reps) {
        _completedReps++;
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _voiceCoach.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _prescription.exerciseName,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
            ),
            Text(
              '${_prescription.sets} sets • ${_prescription.reps} reps prescribed',
              style: const TextStyle(
                color: AppColors.muted,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: _voiceCoach.isMuted ? 'Unmute voice' : 'Mute voice',
            icon: Icon(
              _voiceCoach.isMuted
                  ? Icons.volume_off_rounded
                  : Icons.volume_up_rounded,
              color: AppColors.teal,
            ),
            onPressed: () {
              setState(() {
                _voiceCoach.toggleMute();
              });
            },
          ),
          IconButton(
            tooltip: 'Replay cue',
            icon: const Icon(Icons.replay_rounded, color: AppColors.teal),
            onPressed: () => _voiceCoach.replayLast(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Real-time Voice Subtitle Banner
              ValueListenableBuilder<String>(
                valueListenable: _voiceCoach.currentSubtitleNotifier,
                builder: (context, subtitle, _) {
                  if (subtitle.isEmpty) return const SizedBox.shrink();
                  return Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.pista,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.record_voice_over_rounded,
                          color: AppColors.teal,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            subtitle,
                            style: const TextStyle(
                              color: AppColors.text,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),

              // ── Ghost Mode Live Skeleton Viewport ──────────────────────
              Container(
                height: 250,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFF1E3325),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.14),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    // Grid background
                    CustomPaint(
                      size: Size.infinite,
                      painter: _GhostGridPainter(),
                    ),

                    // Translucent animated reference ghost skeleton
                    GhostSkeletonOverlay(
                      exerciseType: _exercise.type,
                      isTrackingActive: _isRunning,
                    ),

                    // Top indicator tag
                    Positioned(
                      top: 14,
                      left: 14,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFF689653)
                                .withValues(alpha: 0.6),
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.visibility_rounded,
                              size: 14,
                              color: Color(0xFF9FE870),
                            ),
                            SizedBox(width: 6),
                            Text(
                              'GHOST MODE REFERENCE SKELETON',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 10,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Bottom disclaimer pill
                    Positioned(
                      bottom: 12,
                      left: 14,
                      right: 14,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'Translucent reference movement • MediaPipe live AI tracking is not connected',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // Repetition Counter Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.repeat_rounded,
                              color: AppColors.teal,
                              size: 22,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'REPETITIONS (DEMO)',
                              style: TextStyle(
                                color: AppColors.muted,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.pista,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Prescribed: ${_prescription.reps} reps',
                            style: const TextStyle(
                              color: AppColors.teal,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '$_completedReps',
                          style: const TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.w900,
                            color: AppColors.text,
                          ),
                        ),
                        Text(
                          ' / ${_prescription.reps}',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: (_completedReps / _prescription.reps).clamp(
                          0.0,
                          1.0,
                        ),
                        minHeight: 8,
                        backgroundColor: AppColors.pista,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.teal,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _completedReps < _prescription.reps
                            ? _incrementRepDemo
                            : null,
                        icon: const Icon(
                          Icons.add_circle_outline_rounded,
                          size: 18,
                        ),
                        label: const Text('+ 1 Repetition (Demo tap)'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.teal,
                          side: const BorderSide(color: AppColors.border),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // Session Timer
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    const Text(
                      'SESSION TIMER',
                      style: TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: 180,
                      height: 180,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox.expand(
                            child: CircularProgressIndicator(
                              value: _progress,
                              strokeWidth: 10,
                              strokeCap: StrokeCap.round,
                              backgroundColor: AppColors.pista,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                AppColors.teal,
                              ),
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _formattedTime,
                                style: const TextStyle(
                                  color: AppColors.text,
                                  fontSize: 40,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _isFinished
                                    ? 'Session completed'
                                    : _isRunning
                                    ? 'In progress'
                                    : _hasStarted
                                    ? 'Paused'
                                    : 'Ready to begin',
                                style: const TextStyle(
                                  color: AppColors.muted,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),

                    if (!_isFinished)
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _isRunning ? _pauseTimer : _startTimer,
                              icon: Icon(
                                _isRunning
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                              ),
                              label: Text(
                                _isRunning
                                    ? 'Pause'
                                    : _hasStarted
                                    ? 'Resume'
                                    : 'Start',
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _hasStarted ? _finishSession : null,
                              icon: const Icon(Icons.stop_rounded),
                              label: const Text('Finish'),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size.fromHeight(56),
                                foregroundColor: AppColors.teal,
                                side: const BorderSide(color: AppColors.border),
                              ),
                            ),
                          ),
                        ],
                      )
                    else
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _resetSession,
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('Start again'),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Prescribed instructions
              const Text(
                'Prescribed instructions',
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),

              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    for (int i = 0; i < _exercise.instructions.length; i++)
                      Padding(
                        padding: EdgeInsets.only(
                          bottom: i == _exercise.instructions.length - 1
                              ? 0
                              : 14,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              alignment: Alignment.center,
                              decoration: const BoxDecoration(
                                color: AppColors.pista,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '${i + 1}',
                                style: const TextStyle(
                                  color: AppColors.teal,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 3),
                                child: Text(
                                  _exercise.instructions[i],
                                  style: const TextStyle(
                                    color: AppColors.text,
                                    height: 1.4,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Clinician Precautions Box
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.pista,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.healing_rounded,
                      color: AppColors.teal,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Clinician Precaution',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppColors.deepGreen,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            _prescription.precautions,
                            style: const TextStyle(
                              color: AppColors.text,
                              fontSize: 12,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GhostGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF689653).withValues(alpha: 0.12)
      ..strokeWidth = 1;

    const step = 28.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
