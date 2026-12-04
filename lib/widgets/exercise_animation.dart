import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme.dart';

/// Displays a looping, custom-drawn athletic stick-figure animation
/// demonstrating how to perform each exercise.
class ExerciseAnimationWidget extends StatefulWidget {
  final String exerciseId;
  final double size;
  final bool showBorder;

  const ExerciseAnimationWidget({
    super.key,
    required this.exerciseId,
    this.size = 140,
    this.showBorder = true,
  });

  @override
  State<ExerciseAnimationWidget> createState() =>
      _ExerciseAnimationWidgetState();
}

class _ExerciseAnimationWidgetState extends State<ExerciseAnimationWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  Duration get _cycleDuration => switch (widget.exerciseId) {
        'flutter-kicks' || 'high-knees' || 'mountain-climbers' =>
          const Duration(milliseconds: 900),
        'burpees' => const Duration(milliseconds: 2200),
        'plank' || 'side-plank' => const Duration(milliseconds: 2000),
        _ => const Duration(milliseconds: 1500),
      };

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: _cycleDuration)
      ..repeat();
  }

  @override
  void didUpdateWidget(covariant ExerciseAnimationWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.exerciseId != widget.exerciseId) {
      _controller.duration = _cycleDuration;
      _controller
        ..reset()
        ..repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.size,
      height: widget.size,
      decoration: widget.showBorder
          ? BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.accent.withValues(alpha: 0.25),
              ),
            )
          : null,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (_, __) => CustomPaint(
            size: Size.square(widget.size),
            painter: _ExerciseFigurePainter(
              exerciseId: widget.exerciseId,
              t: _controller.value,
            ),
          ),
        ),
      ),
    );
  }
}

class _ExerciseFigurePainter extends CustomPainter {
  final String exerciseId;
  final double t; // 0..1

  _ExerciseFigurePainter({required this.exerciseId, required this.t});

  // Smooth 0 -> 1 -> 0 oscillation
  double get _pingPong => 0.5 - 0.5 * math.cos(t * 2 * math.pi);

  // Smooth -1 -> +1 -> -1 oscillation
  double get _sine => math.sin(t * 2 * math.pi);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final floorPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.12)
      ..strokeWidth = math.max(1.5, w * 0.015)
      ..strokeCap = StrokeCap.round;

    final bodyPaint = Paint()
      ..color = AppColors.text
      ..strokeWidth = math.max(2.5, w * 0.042)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final secondaryPaint = Paint()
      ..color = AppColors.accentLight.withValues(alpha: 0.85)
      ..strokeWidth = math.max(2.0, w * 0.036)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final headPaint = Paint()
      ..color = AppColors.accent
      ..style = PaintingStyle.fill;

    final jointPaint = Paint()
      ..color = AppColors.accent
      ..style = PaintingStyle.fill;

    final floorY = h * 0.78;
    canvas.drawLine(Offset(w * 0.1, floorY), Offset(w * 0.9, floorY), floorPaint);

    void limb(Offset a, Offset b, {bool highlight = false}) {
      canvas.drawLine(a, b, highlight ? secondaryPaint : bodyPaint);
    }

    void head(Offset center) {
      canvas.drawCircle(center, w * 0.068, headPaint);
    }

    void joint(Offset p) {
      canvas.drawCircle(p, w * 0.025, jointPaint);
    }

    final p = _pingPong;
    final s = _sine;

    switch (exerciseId) {
      case 'crunches':
        final lift = p * 0.24;
        final hip = Offset(w * 0.44, floorY - h * 0.03);
        final knee = Offset(w * 0.62, floorY - h * 0.20);
        final foot = Offset(w * 0.76, floorY);
        final shoulder = Offset(
          w * (0.22 + lift * 0.14),
          floorY - h * (0.04 + lift),
        );
        final headPos = Offset(
          shoulder.dx - w * 0.07 + lift * w * 0.04,
          shoulder.dy - h * 0.06,
        );
        final elbow = Offset(shoulder.dx + w * 0.06, shoulder.dy - h * 0.08);
        limb(hip, knee);
        limb(knee, foot);
        limb(hip, shoulder, highlight: true);
        limb(shoulder, elbow);
        limb(elbow, headPos);
        head(headPos);
        joint(hip);

      case 'bicycle-crunches':
        final hip = Offset(w * 0.44, floorY - h * 0.04);
        final shoulder = Offset(w * 0.26, floorY - h * 0.14);
        final headPos = Offset(shoulder.dx - w * 0.06, shoulder.dy - h * 0.06);
        final rightLegExt = 0.5 + 0.5 * s;
        final leftLegExt = 0.5 - 0.5 * s;
        final rKnee = Offset(
          w * (0.48 + rightLegExt * 0.16),
          floorY - h * (0.22 - rightLegExt * 0.08),
        );
        final rFoot = Offset(
          rKnee.dx + w * (0.08 + rightLegExt * 0.14),
          floorY - h * (0.14 - rightLegExt * 0.04),
        );
        final lKnee = Offset(
          w * (0.48 + leftLegExt * 0.16),
          floorY - h * (0.22 - leftLegExt * 0.08),
        );
        final lFoot = Offset(
          lKnee.dx + w * (0.08 + leftLegExt * 0.14),
          floorY - h * (0.14 - leftLegExt * 0.04),
        );
        final elbow = Offset(
          shoulder.dx + w * (0.10 + (1 - rightLegExt) * 0.08),
          shoulder.dy - h * 0.08,
        );
        limb(hip, lKnee);
        limb(lKnee, lFoot);
        limb(hip, shoulder, highlight: true);
        limb(hip, rKnee, highlight: true);
        limb(rKnee, rFoot, highlight: true);
        limb(shoulder, elbow, highlight: true);
        head(headPos);
        joint(hip);

      case 'russian-twists':
        final hip = Offset(w * 0.48, floorY - h * 0.04);
        final shoulder = Offset(w * 0.34, floorY - h * 0.28);
        final headPos = Offset(w * 0.30, floorY - h * 0.36);
        final knee = Offset(w * 0.64, floorY - h * 0.20);
        final foot = Offset(w * 0.78, floorY - h * 0.10);
        final twistX = s * w * 0.14;
        final twistY = s.abs() * h * 0.04;
        final hands = Offset(shoulder.dx + w * 0.10 + twistX, shoulder.dy + h * 0.10 + twistY);
        limb(hip, knee);
        limb(knee, foot);
        limb(hip, shoulder, highlight: true);
        limb(shoulder, hands, highlight: true);
        head(headPos);
        joint(hands);

      case 'mountain-climbers':
        final shoulder = Offset(w * 0.30, floorY - h * 0.26);
        final hand = Offset(w * 0.28, floorY);
        final hip = Offset(w * 0.56, floorY - h * 0.24);
        final headPos = Offset(w * 0.23, floorY - h * 0.33);
        final driveA = 0.5 + 0.5 * s;
        final driveB = 0.5 - 0.5 * s;
        final kneeA = Offset(w * (0.68 - driveA * 0.24), floorY - h * (0.12 + driveA * 0.08));
        final footA = Offset(kneeA.dx + w * (0.12 - driveA * 0.06), floorY - h * (driveA * 0.06));
        final kneeB = Offset(w * (0.68 - driveB * 0.24), floorY - h * (0.12 + driveB * 0.08));
        final footB = Offset(kneeB.dx + w * (0.12 - driveB * 0.06), floorY - h * (driveB * 0.06));
        limb(shoulder, hand);
        limb(hip, kneeB);
        limb(kneeB, footB);
        limb(shoulder, hip, highlight: true);
        limb(hip, kneeA, highlight: true);
        limb(kneeA, footA, highlight: true);
        head(headPos);

      case 'plank':
        final breath = p * h * 0.015;
        final elbow = Offset(w * 0.28, floorY);
        final hand = Offset(w * 0.38, floorY);
        final shoulder = Offset(w * 0.28, floorY - h * 0.16 - breath);
        final hip = Offset(w * 0.55, floorY - h * 0.15 - breath);
        final foot = Offset(w * 0.82, floorY);
        final headPos = Offset(w * 0.20, floorY - h * 0.22 - breath);
        limb(elbow, hand);
        limb(shoulder, elbow);
        limb(shoulder, hip, highlight: true);
        limb(hip, foot);
        head(headPos);
        joint(hip);

      case 'side-plank':
        final lift = p * h * 0.04;
        final elbow = Offset(w * 0.28, floorY);
        final shoulder = Offset(w * 0.28, floorY - h * 0.18 - lift);
        final hip = Offset(w * 0.54, floorY - h * 0.15 - lift);
        final foot = Offset(w * 0.80, floorY);
        final headPos = Offset(w * 0.22, floorY - h * 0.26 - lift);
        final topHand = Offset(shoulder.dx + w * 0.04, shoulder.dy - h * 0.18);
        limb(shoulder, elbow);
        limb(shoulder, hip, highlight: true);
        limb(hip, foot);
        limb(shoulder, topHand, highlight: true);
        head(headPos);
        joint(hip);

      case 'leg-raises':
        final angle = p * (math.pi * 0.44);
        final hip = Offset(w * 0.44, floorY - h * 0.03);
        final shoulder = Offset(w * 0.22, floorY - h * 0.04);
        final headPos = Offset(w * 0.15, floorY - h * 0.07);
        final legLen = w * 0.36;
        final foot = Offset(
          hip.dx + legLen * math.cos(angle),
          hip.dy - legLen * math.sin(angle),
        );
        limb(shoulder, hip);
        limb(hip, foot, highlight: true);
        head(headPos);
        joint(hip);

      case 'flutter-kicks':
        final hip = Offset(w * 0.44, floorY - h * 0.04);
        final shoulder = Offset(w * 0.22, floorY - h * 0.06);
        final headPos = Offset(w * 0.15, floorY - h * 0.09);
        final kickA = h * (0.10 + s * 0.08);
        final kickB = h * (0.10 - s * 0.08);
        limb(shoulder, hip);
        limb(hip, Offset(w * 0.80, floorY - kickB));
        limb(hip, Offset(w * 0.80, floorY - kickA), highlight: true);
        head(headPos);

      case 'dead-bug':
        final hip = Offset(w * 0.46, floorY - h * 0.04);
        final shoulder = Offset(w * 0.26, floorY - h * 0.04);
        final headPos = Offset(w * 0.18, floorY - h * 0.08);
        final ext = p;
        // Static bent leg + raised arm
        final kneeStatic = Offset(w * 0.48, floorY - h * 0.22);
        final footStatic = Offset(w * 0.60, floorY - h * 0.22);
        final armStatic = Offset(shoulder.dx, shoulder.dy - h * 0.22);
        // Moving opposite arm & leg
        final armMoving = Offset(
          shoulder.dx - ext * w * 0.14,
          shoulder.dy - (1 - ext) * h * 0.22 - ext * h * 0.04,
        );
        final footMoving = Offset(
          w * (0.60 + ext * 0.20),
          floorY - h * (0.22 - ext * 0.16),
        );
        limb(shoulder, hip);
        limb(hip, kneeStatic);
        limb(kneeStatic, footStatic);
        limb(shoulder, armStatic);
        limb(shoulder, armMoving, highlight: true);
        limb(hip, footMoving, highlight: true);
        head(headPos);

      case 'heel-touches':
        final hip = Offset(w * 0.44, floorY - h * 0.03);
        final knee = Offset(w * 0.62, floorY - h * 0.20);
        final foot = Offset(w * 0.74, floorY);
        final shoulder = Offset(w * 0.26, floorY - h * 0.10);
        final headPos = Offset(w * 0.20, floorY - h * 0.16);
        final reach = Offset(w * (0.50 + s * 0.16), floorY - h * 0.04);
        limb(hip, knee);
        limb(knee, foot);
        limb(hip, shoulder, highlight: true);
        limb(shoulder, reach, highlight: true);
        head(headPos);

      case 'woodchoppers':
        final footL = Offset(w * 0.36, floorY);
        final footR = Offset(w * 0.64, floorY);
        final hip = Offset(w * 0.50, floorY - h * 0.24);
        final shoulder = Offset(w * (0.50 + s * 0.05), floorY - h * 0.44);
        final headPos = Offset(shoulder.dx, shoulder.dy - h * 0.08);
        final hands = Offset(
          w * (0.50 + (0.5 - p) * 0.34),
          floorY - h * (0.24 + (1 - p) * 0.32),
        );
        limb(hip, footL);
        limb(hip, footR);
        limb(hip, shoulder);
        limb(shoulder, hands, highlight: true);
        head(headPos);
        joint(hands);

      case 'burpees':
        // 4 phases in 0..1: 0-0.25 squat, 0.25-0.65 plank, 0.65-0.85 squat, 0.85-1 jump
        if (t < 0.25 || (t >= 0.65 && t < 0.85)) {
          // Squat
          final hip = Offset(w * 0.48, floorY - h * 0.16);
          final knee = Offset(w * 0.56, floorY - h * 0.10);
          final foot = Offset(w * 0.46, floorY);
          final shoulder = Offset(w * 0.44, floorY - h * 0.30);
          final hand = Offset(w * 0.36, floorY);
          final headPos = Offset(w * 0.42, floorY - h * 0.38);
          limb(hip, knee);
          limb(knee, foot);
          limb(hip, shoulder, highlight: true);
          limb(shoulder, hand);
          head(headPos);
        } else if (t >= 0.25 && t < 0.65) {
          // Plank
          final shoulder = Offset(w * 0.30, floorY - h * 0.24);
          final hand = Offset(w * 0.30, floorY);
          final hip = Offset(w * 0.55, floorY - h * 0.21);
          final foot = Offset(w * 0.82, floorY);
          final headPos = Offset(w * 0.23, floorY - h * 0.31);
          limb(shoulder, hand);
          limb(shoulder, hip, highlight: true);
          limb(hip, foot);
          head(headPos);
        } else {
          // Jump!
          final jump = h * 0.10;
          final hip = Offset(w * 0.50, floorY - h * 0.28 - jump);
          final foot = Offset(w * 0.50, floorY - jump);
          final shoulder = Offset(w * 0.50, floorY - h * 0.48 - jump);
          final headPos = Offset(w * 0.50, floorY - h * 0.56 - jump);
          final handL = Offset(w * 0.42, headPos.dy - h * 0.08);
          final handR = Offset(w * 0.58, headPos.dy - h * 0.08);
          limb(hip, foot);
          limb(hip, shoulder, highlight: true);
          limb(shoulder, handL, highlight: true);
          limb(shoulder, handR, highlight: true);
          head(headPos);
        }

      case 'high-knees':
        final hip = Offset(w * 0.50, floorY - h * 0.26);
        final shoulder = Offset(w * 0.50, floorY - h * 0.46);
        final headPos = Offset(w * 0.50, floorY - h * 0.55);
        final liftA = 0.5 + 0.5 * s;
        final liftB = 0.5 - 0.5 * s;
        final kneeA = Offset(w * 0.58, floorY - h * (0.14 + liftA * 0.16));
        final footA = Offset(w * 0.56, floorY - h * (liftA * 0.16));
        final kneeB = Offset(w * 0.44, floorY - h * (0.14 + liftB * 0.16));
        final footB = Offset(w * 0.44, floorY - h * (liftB * 0.16));
        final handA = Offset(w * 0.40, shoulder.dy + h * (0.14 - liftA * 0.10));
        final handB = Offset(w * 0.60, shoulder.dy + h * (0.14 - liftB * 0.10));
        limb(hip, kneeB);
        limb(kneeB, footB);
        limb(hip, kneeA, highlight: true);
        limb(kneeA, footA, highlight: true);
        limb(hip, shoulder);
        limb(shoulder, handA);
        limb(shoulder, handB, highlight: true);
        head(headPos);

      case 'plank-hip-dips':
        final dip = s * h * 0.06;
        final elbow = Offset(w * 0.28, floorY);
        final hand = Offset(w * 0.38, floorY);
        final shoulder = Offset(w * 0.28, floorY - h * 0.16);
        final hip = Offset(w * 0.55, floorY - h * 0.14 + dip);
        final foot = Offset(w * 0.82, floorY);
        final headPos = Offset(w * 0.20, floorY - h * 0.22);
        limb(elbow, hand);
        limb(shoulder, elbow);
        limb(shoulder, hip, highlight: true);
        limb(hip, foot, highlight: true);
        head(headPos);
        joint(hip);

      case 'reverse-crunches':
        final curl = p;
        final shoulder = Offset(w * 0.24, floorY - h * 0.04);
        final headPos = Offset(w * 0.17, floorY - h * 0.08);
        final hip = Offset(w * 0.46, floorY - h * (0.04 + curl * 0.10));
        final knee = Offset(w * (0.56 - curl * 0.18), floorY - h * (0.20 + curl * 0.08));
        final foot = Offset(knee.dx + w * 0.10, knee.dy + h * 0.06);
        limb(shoulder, hip, highlight: true);
        limb(hip, knee, highlight: true);
        limb(knee, foot);
        head(headPos);
        joint(hip);

      case 'toe-touches':
        final reach = p;
        final hip = Offset(w * 0.46, floorY - h * 0.03);
        final foot = Offset(w * 0.48, floorY - h * 0.42);
        final shoulder = Offset(w * (0.24 + reach * 0.10), floorY - h * (0.04 + reach * 0.18));
        final headPos = Offset(shoulder.dx - w * 0.06, shoulder.dy - h * 0.06);
        final hand = Offset(
          w * (0.28 + reach * 0.18),
          floorY - h * (0.22 + reach * 0.18),
        );
        limb(hip, foot);
        limb(hip, shoulder, highlight: true);
        limb(shoulder, hand, highlight: true);
        head(headPos);

      case 'v-ups':
        final v = p;
        final hip = Offset(w * 0.48, floorY - h * 0.03);
        final shoulder = Offset(
          w * (0.22 + v * 0.16),
          floorY - h * (0.04 + v * 0.26),
        );
        final headPos = Offset(shoulder.dx - w * 0.05, shoulder.dy - h * 0.06);
        final foot = Offset(
          w * (0.78 - v * 0.18),
          floorY - h * (0.03 + v * 0.30),
        );
        final hand = Offset(
          shoulder.dx + w * (v * 0.18 - (1 - v) * 0.12),
          shoulder.dy - h * (v * 0.04),
        );
        limb(hip, shoulder, highlight: true);
        limb(hip, foot, highlight: true);
        limb(shoulder, hand, highlight: true);
        head(headPos);
        joint(hip);

      case 'jumping-jacks':
        final spread = p;
        final jump = spread * h * 0.04;
        final hip = Offset(w * 0.50, floorY - h * 0.26 - jump);
        final shoulder = Offset(w * 0.50, floorY - h * 0.46 - jump);
        final headPos = Offset(w * 0.50, floorY - h * 0.55 - jump);
        final footL = Offset(w * (0.46 - spread * 0.14), floorY - jump);
        final footR = Offset(w * (0.54 + spread * 0.14), floorY - jump);
        final handL = Offset(
          w * (0.40 - spread * 0.04),
          shoulder.dy + h * (0.16 - spread * 0.32),
        );
        final handR = Offset(
          w * (0.60 + spread * 0.04),
          shoulder.dy + h * (0.16 - spread * 0.32),
        );
        limb(hip, footL);
        limb(hip, footR);
        limb(hip, shoulder);
        limb(shoulder, handL, highlight: true);
        limb(shoulder, handR, highlight: true);
        head(headPos);

      default:
        // Fallback pulse
        final hip = Offset(w * 0.50, floorY - h * 0.24);
        final shoulder = Offset(w * 0.50, floorY - h * 0.44);
        head(Offset(w * 0.50, floorY - h * 0.54));
        limb(hip, shoulder, highlight: true);
        limb(hip, Offset(w * 0.42, floorY));
        limb(hip, Offset(w * 0.58, floorY));
    }
  }

  @override
  bool shouldRepaint(covariant _ExerciseFigurePainter oldDelegate) =>
      oldDelegate.t != t || oldDelegate.exerciseId != exerciseId;
}
