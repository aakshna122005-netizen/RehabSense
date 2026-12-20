import 'package:flutter/material.dart';

import '../theme.dart';

class SessionCompleteScreen extends StatefulWidget {
  final String exerciseName;
  final int elapsedSeconds;
  final int completedReps;
  final int prescribedReps;
  final int sets;
  final String? prescriptionId;

  const SessionCompleteScreen({
    super.key,
    required this.exerciseName,
    required this.elapsedSeconds,
    this.completedReps = 10,
    this.prescribedReps = 10,
    this.sets = 3,
    this.prescriptionId,
  });

  @override
  State<SessionCompleteScreen> createState() => _SessionCompleteScreenState();
}

class _SessionCompleteScreenState extends State<SessionCompleteScreen>
    with SingleTickerProviderStateMixin {
  int _selectedPain = -1;
  double _rpeScore = 3.0; // 1-10 Borg CR10 Scale

  late AnimationController _rewardController;
  late Animation<double> _rewardScale;
  late Animation<double> _rewardFade;

  static const List<Map<String, String>> _painOptions = [
    {'emoji': '😄', 'label': 'No pain'},
    {'emoji': '🙂', 'label': 'Mild'},
    {'emoji': '😐', 'label': 'Moderate'},
    {'emoji': '😟', 'label': 'Severe'},
    {'emoji': '😫', 'label': 'Very severe'},
  ];

  @override
  void initState() {
    super.initState();
    _rewardController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _rewardScale = CurvedAnimation(
      parent: _rewardController,
      curve: Curves.elasticOut,
    );
    _rewardFade = CurvedAnimation(
      parent: _rewardController,
      curve: Curves.easeIn,
    );
    _rewardController.forward();
  }

  @override
  void dispose() {
    _rewardController.dispose();
    super.dispose();
  }

  String get _formattedElapsed {
    final m = (widget.elapsedSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (widget.elapsedSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _saveAndFinish() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Rehabilitation session recorded successfully (Demonstration Mode).',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.pushNamedAndRemoveUntil(context, '/home', (r) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          'Session summary',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
          child: Column(
            children: [
              // Motivational Kerala Deepam & Flower Reward Banner
              FadeTransition(
                opacity: _rewardFade,
                child: ScaleTransition(
                  scale: _rewardScale,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      vertical: 32,
                      horizontal: 24,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF426D3B), Color(0xFF689653)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.deepGreen.withValues(alpha: 0.25),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('🪔', style: TextStyle(fontSize: 64)),
                            SizedBox(width: 14),
                            Text('🌸', style: TextStyle(fontSize: 64)),
                          ],
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Well Done!',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'You have completed your prescribed exercise session.\nKeep up the steady progress!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 15,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white24,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Text(
                            'REHABILITATION SESSION COMPLETED',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.1,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 22),

              // Session Summary Metrics
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Session Overview',
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _summaryRow(
                      Icons.fitness_center_rounded,
                      'Exercise',
                      widget.exerciseName,
                    ),
                    const Divider(color: AppColors.border, height: 22),
                    _summaryRow(
                      Icons.timer_rounded,
                      'Duration',
                      _formattedElapsed,
                    ),
                    const Divider(color: AppColors.border, height: 22),
                    _summaryRow(
                      Icons.repeat_rounded,
                      'Repetitions Completed',
                      '${widget.completedReps} / ${widget.prescribedReps} reps',
                    ),
                    const Divider(color: AppColors.border, height: 22),
                    _summaryRow(
                      Icons.layers_rounded,
                      'Prescribed Sets',
                      '${widget.sets} sets',
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.pista.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            color: AppColors.teal,
                            size: 18,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Repetitions logged under prototype demo mode. Full clinical tracking activates when calibrated pose sensors are connected.',
                              style: TextStyle(
                                color: AppColors.text,
                                fontSize: 11,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Interactive Pain Rating Scale (0 to 4)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'How was your pain during this exercise?',
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Your response helps your clinician adjust your exercise parameters.',
                      style: TextStyle(color: AppColors.muted, fontSize: 13),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(_painOptions.length, (i) {
                        final isSelected = _selectedPain == i;
                        final opt = _painOptions[i];
                        return GestureDetector(
                          onTap: () => setState(() => _selectedPain = i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.pista
                                  : AppColors.bg,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.teal
                                    : AppColors.border,
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  opt['emoji']!,
                                  style: const TextStyle(fontSize: 32),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  opt['label']!,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: isSelected
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                    color: isSelected
                                        ? AppColors.teal
                                        : AppColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // RPE (Rating of Perceived Exertion) Slider
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Perceived Effort (RPE)',
                          style: TextStyle(
                            color: AppColors.text,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.pista,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'Level ${_rpeScore.toInt()} / 10',
                            style: const TextStyle(
                              color: AppColors.teal,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      '1 = Very light, 5 = Moderate, 10 = Maximum effort',
                      style: TextStyle(color: AppColors.muted, fontSize: 12),
                    ),
                    Slider(
                      value: _rpeScore,
                      min: 1.0,
                      max: 10.0,
                      divisions: 9,
                      activeColor: AppColors.teal,
                      inactiveColor: AppColors.pista,
                      onChanged: (val) => setState(() => _rpeScore = val),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 26),

              // Save & Return to Dashboard CTA
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _saveAndFinish,
                  icon: const Icon(
                    Icons.check_circle_outline_rounded,
                    size: 22,
                  ),
                  label: const Text('Save & Return to Home'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.teal,
                    minimumSize: const Size.fromHeight(56),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summaryRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AppColors.pista,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppColors.teal, size: 20),
        ),
        const SizedBox(width: 14),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.muted,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.text,
            fontWeight: FontWeight.w800,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}
