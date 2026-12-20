import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../models/exercise_model.dart';
import '../models/prescription_model.dart';
import '../repositories/prescription_repository.dart';
import '../services/voice_coach_service.dart';
import '../theme.dart';

class CameraCalibrationScreen extends StatefulWidget {
  final PrescriptionModel? prescription;
  final String? exerciseName;

  const CameraCalibrationScreen({
    super.key,
    this.prescription,
    this.exerciseName,
  });

  @override
  State<CameraCalibrationScreen> createState() =>
      _CameraCalibrationScreenState();
}

class _CameraCalibrationScreenState extends State<CameraCalibrationScreen> {
  CameraController? _controller;
  List<CameraDescription> _cameras = [];

  bool _loading = true;
  bool _calibrated = false;
  String? _errorMessage;
  bool _usingFrontCamera = false;

  late PrescriptionModel _prescription;
  late ExerciseModel _exercise;
  final VoiceCoachService _voiceCoach = VoiceCoachService();

  @override
  void initState() {
    super.initState();
    _resolvePrescriptionAndExercise();
    _initializeCamera();
  }

  void _resolvePrescriptionAndExercise() {
    if (widget.prescription != null) {
      _prescription = widget.prescription!;
      _exercise =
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

  Future<void> _initializeCamera({bool useFront = false}) async {
    if (mounted) {
      setState(() {
        _loading = true;
        _errorMessage = null;
        _calibrated = false;
        _usingFrontCamera = useFront;
      });
    }

    final previousController = _controller;
    _controller = null;
    await previousController?.dispose();

    try {
      _cameras = await availableCameras();

      if (_cameras.isEmpty) {
        throw Exception('No camera found on this device.');
      }

      CameraDescription selectedCamera = _cameras.first;
      if (useFront) {
        selectedCamera = _cameras.firstWhere(
          (c) => c.lensDirection == CameraLensDirection.front,
          orElse: () => _cameras.first,
        );
      } else {
        selectedCamera = _cameras.firstWhere(
          (c) => c.lensDirection == CameraLensDirection.back,
          orElse: () => _cameras.first,
        );
      }

      final newController = CameraController(
        selectedCamera,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      _controller = newController;
      await newController.initialize();

      if (!mounted) return;

      setState(() {
        _loading = false;
      });

      // Voice guidance on camera ready
      _voiceCoach.speak(
        'Place your phone on a stable surface, and step back until your full body is visible.',
      );
    } on CameraException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _errorMessage =
            e.description ??
            'Unable to access the camera. Check camera permissions.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _switchCamera() async {
    if (_cameras.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Only one camera is available on this device.'),
        ),
      );
      return;
    }
    await _initializeCamera(useFront: !_usingFrontCamera);
  }

  @override
  void dispose() {
    _controller?.dispose();
    _voiceCoach.stop();
    super.dispose();
  }

  void _confirmSetup() {
    setState(() {
      _calibrated = true;
    });
    _voiceCoach.speak(
      'Great! Your position looks ready. Let\'s begin your exercise.',
    );
  }

  void _proceedToExercise() {
    Navigator.pushReplacementNamed(
      context,
      '/exercise',
      arguments: {
        'prescription': _prescription,
        'exercise': _exercise,
        'exerciseName': _prescription.exerciseName,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Camera calibration',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
            ),
            Text(
              _prescription.exerciseName,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.muted,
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
            tooltip: 'Replay voice prompt',
            icon: const Icon(Icons.replay_rounded, color: AppColors.teal),
            onPressed: () => _voiceCoach.replayLast(),
          ),
          IconButton(
            tooltip: 'Switch camera',
            icon: const Icon(
              Icons.flip_camera_ios_outlined,
              color: AppColors.teal,
            ),
            onPressed: _loading ? null : _switchCamera,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Real-time Spoken Subtitle Banner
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

              // Camera viewfinder card
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: AspectRatio(
                  aspectRatio: 3 / 4,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (_loading)
                        const Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircularProgressIndicator(color: Colors.white),
                              SizedBox(height: 12),
                              Text(
                                'Initializing camera feed...',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        )
                      else if (_errorMessage != null)
                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.videocam_off_outlined,
                                color: Colors.white,
                                size: 48,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _errorMessage!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  height: 1.5,
                                ),
                              ),
                              const SizedBox(height: 18),
                              FilledButton(
                                onPressed: () => _initializeCamera(),
                                child: const Text('Try again'),
                              ),
                            ],
                          ),
                        )
                      else if (controller != null &&
                          controller.value.isInitialized)
                        CameraPreview(controller),

                      // Framing guideline box
                      if (!_loading && _errorMessage == null)
                        IgnorePointer(
                          child: Padding(
                            padding: const EdgeInsets.all(22),
                            child: Container(
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: _calibrated
                                      ? const Color(0xFF9FE870)
                                      : Colors.white70,
                                  width: _calibrated ? 3 : 2,
                                ),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      _calibrated
                                          ? Icons.check_circle_rounded
                                          : Icons.accessibility_new_rounded,
                                      color: _calibrated
                                          ? const Color(0xFF9FE870)
                                          : Colors.white70,
                                      size: 76,
                                    ),
                                    const SizedBox(height: 12),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 7,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(
                                          alpha: 0.65,
                                        ),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        _calibrated
                                            ? 'POSITION CONFIRMED READY'
                                            : 'ALIGN FULL BODY INSIDE FRAME',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: _calibrated
                                              ? const Color(0xFF9FE870)
                                              : Colors.white,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 11,
                                          letterSpacing: 0.8,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),

                      // Camera preview pill tag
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
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.circle,
                                color: Color(0xFF9FE870),
                                size: 8,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'LIVE CAMERA PREVIEW',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // Checklist & Instructions
              const Text(
                'Setup checklist',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 12),

              _instructionStep(
                icon: Icons.stay_current_portrait_rounded,
                title: 'Place phone on a stable surface',
                subtitle: 'Prop your phone upright on a table or chair about 2 meters away.',
                onPromptTap: () => _voiceCoach.speak(
                  'Place your phone on a stable surface, propped securely upright.',
                  force: true,
                ),
              ),
              _instructionStep(
                icon: Icons.directions_walk_rounded,
                title: 'Move back until full body & feet are in frame',
                subtitle: 'Ensure your chair, head, arms and feet are completely visible.',
                onPromptTap: () => _voiceCoach.speak(
                  'Please move back a little so your full body and feet are clearly visible.',
                  force: true,
                ),
              ),
              _instructionStep(
                icon: Icons.wb_sunny_outlined,
                title: 'Check room lighting',
                subtitle: 'Ensure the room is well-lit and avoid standing directly in front of bright windows.',
                onPromptTap: () => _voiceCoach.speak(
                  'Please check your lighting. Avoid strong backlighting behind you.',
                  force: true,
                ),
              ),

              const SizedBox(height: 16),

              // Honest Fallback Notice
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.pista.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      color: AppColors.teal,
                      size: 22,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _calibrated
                            ? 'Setup confirmed manually. MediaPipe Pose AI automatic landmark detection is not connected. The exercise will guide you with an animated reference ghost skeleton.'
                            : 'Camera hardware preview active. Automated skeletal body detection requires MediaPipe integration. Please visually verify your framing in the guideline box above.',
                        style: const TextStyle(
                          color: AppColors.text,
                          height: 1.45,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Confirm Setup Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _loading || _errorMessage != null
                      ? null
                      : _confirmSetup,
                  icon: Icon(
                    _calibrated
                        ? Icons.check_circle_rounded
                        : Icons.center_focus_strong_rounded,
                  ),
                  label: Text(
                    _calibrated
                        ? 'Position confirmed ready'
                        : 'Confirm camera position',
                  ),
                ),
              ),

              if (_calibrated) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _proceedToExercise,
                    icon: const Icon(Icons.play_arrow_rounded, size: 24),
                    label: Text(
                      'Begin ${_prescription.exerciseName} with Ghost Overlay →',
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.deepGreen,
                      minimumSize: const Size.fromHeight(54),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _instructionStep({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onPromptTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.pista,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.teal, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 12,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Listen to instruction',
            icon: const Icon(
              Icons.volume_up_outlined,
              color: AppColors.teal,
              size: 20,
            ),
            onPressed: onPromptTap,
          ),
        ],
      ),
    );
  }
}
