import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/exercise_model.dart';
import '../theme.dart';

/// Renders a dedicated vector illustration for Seated Arm Raise.
class SeatedArmRaiseIllustration extends StatelessWidget {
  final double size;
  final bool animate;

  const SeatedArmRaiseIllustration({
    super.key,
    this.size = 120,
    this.animate = false,
  });

  @override
  Widget build(BuildContext context) {
    if (!animate) {
      return CustomPaint(
        size: Size(size, size),
        painter: _ArmRaisePainter(progress: 0.85),
      );
    }
    return _AnimatedIllustrationWrapper(
      size: size,
      builder: (progress) => CustomPaint(
        size: Size(size, size),
        painter: _ArmRaisePainter(progress: progress),
      ),
    );
  }
}

/// Renders a dedicated vector illustration for Seated Knee Extension.
class SeatedKneeExtensionIllustration extends StatelessWidget {
  final double size;
  final bool animate;

  const SeatedKneeExtensionIllustration({
    super.key,
    this.size = 120,
    this.animate = false,
  });

  @override
  Widget build(BuildContext context) {
    if (!animate) {
      return CustomPaint(
        size: Size(size, size),
        painter: _KneeExtensionPainter(progress: 0.9),
      );
    }
    return _AnimatedIllustrationWrapper(
      size: size,
      builder: (progress) => CustomPaint(
        size: Size(size, size),
        painter: _KneeExtensionPainter(progress: progress),
      ),
    );
  }
}

/// Helper wrapper that loops a smooth sine-wave animation for illustrations.
class _AnimatedIllustrationWrapper extends StatefulWidget {
  final double size;
  final Widget Function(double progress) builder;

  const _AnimatedIllustrationWrapper({
    required this.size,
    required this.builder,
  });

  @override
  State<_AnimatedIllustrationWrapper> createState() =>
      _AnimatedIllustrationWrapperState();
}

class _AnimatedIllustrationWrapperState
    extends State<_AnimatedIllustrationWrapper>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final curved = Curves.easeInOutSine.transform(_controller.value);
        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: widget.builder(curved),
        );
      },
    );
  }
}

/// Custom painter for Seated Arm Raise.
class _ArmRaisePainter extends CustomPainter {
  final double progress; // 0.0 to 1.0

  _ArmRaisePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 100.0;

    final chairPaint = Paint()
      ..color = AppColors.border
      ..strokeWidth = 3.0 * scale
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final bodyPaint = Paint()
      ..color = AppColors.teal
      ..strokeWidth = 4.0 * scale
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final headPaint = Paint()
      ..color = AppColors.teal
      ..style = PaintingStyle.fill;

    final arcPaint = Paint()
      ..color = const Color(0xFF689653).withValues(alpha: 0.35)
      ..strokeWidth = 2.0 * scale
      ..style = PaintingStyle.stroke;

    // Chair outline (Side-view seated)
    final backTop = Offset(30 * scale, 35 * scale);
    final seatBack = Offset(30 * scale, 65 * scale);
    final seatFront = Offset(60 * scale, 65 * scale);
    final legBack = Offset(30 * scale, 90 * scale);
    final legFront = Offset(60 * scale, 90 * scale);

    canvas.drawLine(backTop, seatBack, chairPaint);
    canvas.drawLine(seatBack, seatFront, chairPaint);
    canvas.drawLine(seatBack, legBack, chairPaint);
    canvas.drawLine(seatFront, legFront, chairPaint);

    // Seated human torso & head
    final headCenter = Offset(42 * scale, 24 * scale);
    canvas.drawCircle(headCenter, 7.5 * scale, headPaint);

    final neck = Offset(42 * scale, 32 * scale);
    final pelvis = Offset(42 * scale, 64 * scale);
    canvas.drawLine(neck, pelvis, bodyPaint);

    // Thigh and lower leg (Seated)
    final knee = Offset(66 * scale, 64 * scale);
    final foot = Offset(66 * scale, 88 * scale);
    canvas.drawLine(pelvis, knee, bodyPaint);
    canvas.drawLine(knee, foot, bodyPaint);

    // Arm movement: from lap (progress 0) to overhead (progress 1)
    final shoulder = Offset(42 * scale, 36 * scale);
    // Angle varies from -20 deg (down forward) to -140 deg (high raise)
    final angle = (-20 - (progress * 110)) * (math.pi / 180);
    final armLen = 28 * scale;
    final hand = Offset(
      shoulder.dx + armLen * math.cos(angle),
      shoulder.dy + armLen * math.sin(angle),
    );

    // Motion arc guide
    final arcRect = Rect.fromCircle(center: shoulder, radius: armLen);
    canvas.drawArc(
      arcRect,
      -130 * math.pi / 180,
      100 * math.pi / 180,
      false,
      arcPaint,
    );

    // Arm line & hand joint
    canvas.drawLine(shoulder, hand, bodyPaint);
    canvas.drawCircle(
      hand,
      3.5 * scale,
      Paint()..color = const Color(0xFF9FE870),
    );
    canvas.drawCircle(
      shoulder,
      3.5 * scale,
      Paint()..color = AppColors.deepGreen,
    );
  }

  @override
  bool shouldRepaint(covariant _ArmRaisePainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Custom painter for Seated Knee Extension.
class _KneeExtensionPainter extends CustomPainter {
  final double progress; // 0.0 to 1.0

  _KneeExtensionPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 100.0;

    final chairPaint = Paint()
      ..color = AppColors.border
      ..strokeWidth = 3.0 * scale
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final bodyPaint = Paint()
      ..color = AppColors.teal
      ..strokeWidth = 4.0 * scale
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final headPaint = Paint()
      ..color = AppColors.teal
      ..style = PaintingStyle.fill;

    final arcPaint = Paint()
      ..color = const Color(0xFF689653).withValues(alpha: 0.35)
      ..strokeWidth = 2.0 * scale
      ..style = PaintingStyle.stroke;

    // Chair outline
    final backTop = Offset(26 * scale, 35 * scale);
    final seatBack = Offset(26 * scale, 65 * scale);
    final seatFront = Offset(54 * scale, 65 * scale);
    final legBack = Offset(26 * scale, 90 * scale);
    final legFront = Offset(54 * scale, 90 * scale);

    canvas.drawLine(backTop, seatBack, chairPaint);
    canvas.drawLine(seatBack, seatFront, chairPaint);
    canvas.drawLine(seatBack, legBack, chairPaint);
    canvas.drawLine(seatFront, legFront, chairPaint);

    // Seated human torso & head
    final headCenter = Offset(36 * scale, 24 * scale);
    canvas.drawCircle(headCenter, 7.5 * scale, headPaint);

    final neck = Offset(36 * scale, 32 * scale);
    final pelvis = Offset(36 * scale, 64 * scale);
    canvas.drawLine(neck, pelvis, bodyPaint);

    // Arms resting on thighs
    final shoulder = Offset(36 * scale, 36 * scale);
    final hand = Offset(52 * scale, 60 * scale);
    canvas.drawLine(shoulder, hand, bodyPaint);

    // Thigh
    final knee = Offset(58 * scale, 64 * scale);
    canvas.drawLine(pelvis, knee, bodyPaint);

    // Knee extension: lower leg extends forward from vertical (90 deg) to horizontal (0 deg)
    // angle from knee: 90 deg (down) to 10 deg (nearly straight forward)
    final kneeAngle = (90 - (progress * 80)) * (math.pi / 180);
    final shinLen = 26 * scale;
    final foot = Offset(
      knee.dx + shinLen * math.cos(kneeAngle),
      knee.dy + shinLen * math.sin(kneeAngle),
    );

    // Motion arc guide
    final arcRect = Rect.fromCircle(center: knee, radius: shinLen);
    canvas.drawArc(
      arcRect,
      10 * math.pi / 180,
      80 * math.pi / 180,
      false,
      arcPaint,
    );

    // Leg & joints
    canvas.drawLine(knee, foot, bodyPaint);
    canvas.drawCircle(knee, 4.0 * scale, Paint()..color = AppColors.deepGreen);
    canvas.drawCircle(
      foot,
      3.5 * scale,
      Paint()..color = const Color(0xFF9FE870),
    );
  }

  @override
  bool shouldRepaint(covariant _KneeExtensionPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Interactive/Animated rehabilitation character for the Welcome experience.
class AnimatedRehabWelcomeCharacter extends StatefulWidget {
  final double size;

  const AnimatedRehabWelcomeCharacter({super.key, this.size = 200});

  @override
  State<AnimatedRehabWelcomeCharacter> createState() =>
      _AnimatedRehabWelcomeCharacterState();
}

class _AnimatedRehabWelcomeCharacterState
    extends State<AnimatedRehabWelcomeCharacter>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final curve = Curves.easeInOutSine.transform(_controller.value);
        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: CustomPaint(
            painter: _WelcomeRehabFigurePainter(progress: curve),
          ),
        );
      },
    );
  }
}

class _WelcomeRehabFigurePainter extends CustomPainter {
  final double progress;

  _WelcomeRehabFigurePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final scale = size.width / 200.0;

    // Gentle breathing offset
    final breathDy = 2.5 * scale * (1.0 - progress);

    final bonePaint = Paint()
      ..color = const Color(0xFF426D3B)
      ..strokeWidth = 5.0 * scale
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final ghostArmPaint = Paint()
      ..color = const Color(0xFF689653)
      ..strokeWidth = 4.5 * scale
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final jointFill = Paint()
      ..color = const Color(0xFFD9EDC8)
      ..style = PaintingStyle.fill;

    final jointStroke = Paint()
      ..color = const Color(0xFF426D3B)
      ..strokeWidth = 2.0 * scale
      ..style = PaintingStyle.stroke;

    // Chair base
    final chairPaint = Paint()
      ..color = AppColors.border
      ..strokeWidth = 4.0 * scale
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(cx - 38 * scale, cy + 20 * scale),
      Offset(cx - 38 * scale, cy - 30 * scale),
      chairPaint,
    );
    canvas.drawLine(
      Offset(cx - 38 * scale, cy + 20 * scale),
      Offset(cx + 10 * scale, cy + 20 * scale),
      chairPaint,
    );
    canvas.drawLine(
      Offset(cx - 38 * scale, cy + 20 * scale),
      Offset(cx - 38 * scale, cy + 70 * scale),
      chairPaint,
    );
    canvas.drawLine(
      Offset(cx + 10 * scale, cy + 20 * scale),
      Offset(cx + 10 * scale, cy + 70 * scale),
      chairPaint,
    );

    // Head
    final head = Offset(cx - 15 * scale, cy - 45 * scale - breathDy);
    canvas.drawCircle(head, 14 * scale, jointFill);
    canvas.drawCircle(head, 14 * scale, jointStroke);

    // Spine
    final neck = Offset(cx - 15 * scale, cy - 31 * scale - breathDy);
    final pelvis = Offset(cx - 20 * scale, cy + 18 * scale);
    canvas.drawLine(neck, pelvis, bonePaint);

    // Thigh & Lower Leg
    final knee = Offset(cx + 22 * scale, cy + 18 * scale);
    final foot = Offset(cx + 22 * scale, cy + 68 * scale);
    canvas.drawLine(pelvis, knee, bonePaint);
    canvas.drawLine(knee, foot, bonePaint);

    // Arm moving smoothly upward (rehab raise)
    final shoulder = Offset(cx - 15 * scale, cy - 22 * scale - breathDy);
    // Smooth angle from -30 deg to -120 deg
    final armAngle = (-25 - (progress * 90)) * (math.pi / 180);
    final elbow = Offset(
      shoulder.dx + 25 * scale * math.cos(armAngle),
      shoulder.dy + 25 * scale * math.sin(armAngle),
    );
    final hand = Offset(
      elbow.dx + 22 * scale * math.cos(armAngle - 0.2),
      elbow.dy + 22 * scale * math.sin(armAngle - 0.2),
    );

    canvas.drawLine(shoulder, elbow, ghostArmPaint);
    canvas.drawLine(elbow, hand, ghostArmPaint);

    // Joints
    final joints = [neck, pelvis, knee, foot, shoulder, elbow, hand];
    for (final j in joints) {
      canvas.drawCircle(j, 4.5 * scale, jointFill);
      canvas.drawCircle(j, 4.5 * scale, jointStroke);
    }
  }

  @override
  bool shouldRepaint(covariant _WelcomeRehabFigurePainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Translucent Ghost Skeleton Overlay for Ghost Mode Exercise Screen.
class GhostSkeletonOverlay extends StatefulWidget {
  final ExerciseType exerciseType;
  final bool isTrackingActive;

  const GhostSkeletonOverlay({
    super.key,
    required this.exerciseType,
    this.isTrackingActive = true,
  });

  @override
  State<GhostSkeletonOverlay> createState() => _GhostSkeletonOverlayState();
}

class _GhostSkeletonOverlayState extends State<GhostSkeletonOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animController,
      builder: (context, _) {
        final progress = Curves.easeInOutSine.transform(_animController.value);
        return CustomPaint(
          size: Size.infinite,
          painter: _GhostSkeletonPainter(
            exerciseType: widget.exerciseType,
            progress: progress,
          ),
        );
      },
    );
  }
}

class _GhostSkeletonPainter extends CustomPainter {
  final ExerciseType exerciseType;
  final double progress;

  _GhostSkeletonPainter({required this.exerciseType, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    // Translucent Pista-Green Ghost Theme
    final ghostBonePaint = Paint()
      ..color = const Color(0xFF9FE870).withValues(alpha: 0.65)
      ..strokeWidth = 5.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final movingBonePaint = Paint()
      ..color = const Color(0xFFD9EDC8).withValues(alpha: 0.85)
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final ghostJointPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..style = PaintingStyle.fill;

    final jointGlow = Paint()
      ..color = const Color(0xFF689653).withValues(alpha: 0.5)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    // Head
    final head = Offset(cx, cy - 60);
    canvas.drawCircle(head, 15, ghostJointPaint);
    canvas.drawCircle(head, 15, jointGlow);

    // Spine
    final neck = Offset(cx, cy - 45);
    final pelvis = Offset(cx, cy + 12);
    canvas.drawLine(neck, pelvis, ghostBonePaint);

    // Shoulders
    final lShoulder = Offset(cx - 30, cy - 35);
    final rShoulder = Offset(cx + 30, cy - 35);
    canvas.drawLine(lShoulder, rShoulder, ghostBonePaint);

    // Hips
    final lHip = Offset(cx - 20, pelvis.dy);
    final rHip = Offset(cx + 20, pelvis.dy);
    canvas.drawLine(lHip, rHip, ghostBonePaint);

    // Arms & Legs based on Exercise Type
    if (exerciseType == ExerciseType.seatedArmRaise) {
      // Dynamic Arm movement
      // Right arm raises up smoothly with progress
      final armAngle = (-20 - (progress * 110)) * (math.pi / 180);
      final rElbow = Offset(
        rShoulder.dx + 30 * math.cos(armAngle),
        rShoulder.dy + 30 * math.sin(armAngle),
      );
      final rHand = Offset(
        rElbow.dx + 28 * math.cos(armAngle),
        rElbow.dy + 28 * math.sin(armAngle),
      );

      // Left arm stays stable at lap
      final lElbow = Offset(lShoulder.dx - 12, lShoulder.dy + 25);
      final lHand = Offset(lElbow.dx + 4, lElbow.dy + 20);

      canvas.drawLine(lShoulder, lElbow, ghostBonePaint);
      canvas.drawLine(lElbow, lHand, ghostBonePaint);

      // Raised arm highlighted with active movement paint
      canvas.drawLine(rShoulder, rElbow, movingBonePaint);
      canvas.drawLine(rElbow, rHand, movingBonePaint);

      // Normal seated legs
      final lKnee = Offset(lHip.dx - 4, cy + 50);
      final lFoot = Offset(lKnee.dx, cy + 85);
      final rKnee = Offset(rHip.dx + 4, cy + 50);
      final rFoot = Offset(rKnee.dx, cy + 85);

      canvas.drawLine(lHip, lKnee, ghostBonePaint);
      canvas.drawLine(lKnee, lFoot, ghostBonePaint);
      canvas.drawLine(rHip, rKnee, ghostBonePaint);
      canvas.drawLine(rKnee, rFoot, ghostBonePaint);

      // Draw joints
      for (final pt in [
        neck,
        pelvis,
        lShoulder,
        rShoulder,
        lElbow,
        lHand,
        rElbow,
        rHand,
        lHip,
        rHip,
        lKnee,
        lFoot,
        rKnee,
        rFoot,
      ]) {
        canvas.drawCircle(pt, 5.0, ghostJointPaint);
        canvas.drawCircle(pt, 5.0, jointGlow);
      }
    } else {
      // Seated Knee Extension
      // Stable arms on lap
      final lElbow = Offset(lShoulder.dx - 10, lShoulder.dy + 25);
      final lHand = Offset(lElbow.dx + 5, lElbow.dy + 18);
      final rElbow = Offset(rShoulder.dx + 10, rShoulder.dy + 25);
      final rHand = Offset(rElbow.dx - 5, rElbow.dy + 18);

      canvas.drawLine(lShoulder, lElbow, ghostBonePaint);
      canvas.drawLine(lElbow, lHand, ghostBonePaint);
      canvas.drawLine(rShoulder, rElbow, ghostBonePaint);
      canvas.drawLine(rElbow, rHand, ghostBonePaint);

      // Left leg resting on floor
      final lKnee = Offset(lHip.dx - 4, cy + 45);
      final lFoot = Offset(lKnee.dx, cy + 85);
      canvas.drawLine(lHip, lKnee, ghostBonePaint);
      canvas.drawLine(lKnee, lFoot, ghostBonePaint);

      // Right leg actively extending forward
      final rKnee = Offset(rHip.dx + 4, cy + 45);
      // Leg angle from knee: downwards (90 deg) to extended forward (15 deg)
      final legAngle = (90 - (progress * 75)) * (math.pi / 180);
      final rFoot = Offset(
        rKnee.dx + 38 * math.cos(legAngle),
        rKnee.dy + 38 * math.sin(legAngle),
      );

      canvas.drawLine(rHip, rKnee, ghostBonePaint);
      canvas.drawLine(rKnee, rFoot, movingBonePaint);

      for (final pt in [
        neck,
        pelvis,
        lShoulder,
        rShoulder,
        lElbow,
        lHand,
        rElbow,
        rHand,
        lHip,
        rHip,
        lKnee,
        lFoot,
        rKnee,
        rFoot,
      ]) {
        canvas.drawCircle(pt, 5.0, ghostJointPaint);
        canvas.drawCircle(pt, 5.0, jointGlow);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _GhostSkeletonPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.exerciseType != exerciseType;
}
