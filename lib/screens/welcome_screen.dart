import 'package:flutter/material.dart';

import '../models/prescription_model.dart';
import '../repositories/prescription_repository.dart';
import '../theme.dart';
import '../widgets/exercise_illustrations.dart';

class WelcomeScreen extends StatefulWidget {
  final String? patientName;

  const WelcomeScreen({super.key, this.patientName});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  PrescriptionModel? _firstPrescription;
  bool _loadingPrescription = true;

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOutCubic,
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(
          CurvedAnimation(parent: _fadeController, curve: Curves.easeOutCubic),
        );

    _fadeController.forward();
    _loadFirstPrescription();
  }

  Future<void> _loadFirstPrescription() async {
    final prescriptions = await PrescriptionRepository.getTodayPrescriptions();
    if (mounted) {
      setState(() {
        if (prescriptions.isNotEmpty) {
          _firstPrescription = prescriptions.first;
        }
        _loadingPrescription = false;
      });
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  void _goToHome() {
    Navigator.pushReplacementNamed(context, '/home');
  }

  void _startPrescribedExercise() {
    if (_firstPrescription != null) {
      Navigator.pushReplacementNamed(
        context,
        '/calibration',
        arguments: _firstPrescription,
      );
    } else {
      _goToHome();
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayName = widget.patientName ?? 'Alex';

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 26,
                  vertical: 24,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Header logo badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.pista,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.spa_rounded,
                              color: AppColors.teal,
                              size: 18,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'RehabSense',
                              style: TextStyle(
                                color: AppColors.teal,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Friendly Greeting
                      Text(
                        'Welcome back,\n$displayName! 👋',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 32,
                          height: 1.2,
                          fontWeight: FontWeight.w900,
                          color: AppColors.text,
                          letterSpacing: -0.5,
                        ),
                      ),

                      const SizedBox(height: 10),

                      const Text(
                        'Small steps, stronger recovery.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: AppColors.muted,
                        ),
                      ),

                      const SizedBox(height: 28),

                      // Animated Rehabilitation Figure Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(color: AppColors.border),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.text.withValues(alpha: 0.05),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            const AnimatedRehabWelcomeCharacter(size: 190),
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.pista.withValues(alpha: 0.6),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                '🌿 Gentle seated rehabilitation movement',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.deepGreen,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 30),

                      // Start Today's Exercise CTA
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _loadingPrescription
                              ? null
                              : _startPrescribedExercise,
                          icon: const Icon(Icons.play_arrow_rounded, size: 24),
                          label: Text(
                            _firstPrescription != null
                                ? "Start Today's Exercise (${_firstPrescription!.exerciseName})"
                                : "Start Today's Exercise",
                          ),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            textStyle: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Skip / Go to Dashboard Button
                      SizedBox(
                        width: double.infinity,
                        child: TextButton(
                          onPressed: _goToHome,
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.teal,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: const Text(
                            'Go to Rehabilitation Home →',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
