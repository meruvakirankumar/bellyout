import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme.dart';

/// Displays a looping, anatomically proportioned athletic figure animation
/// demonstrating proper form and muscle engagement for each exercise.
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
          const Duration(milliseconds: 950),
        'burpees' => const Duration(milliseconds: 2400),
        'plank' || 'side-plank' => const Duration(milliseconds: 2000),
        _ => const Duration(milliseconds: 1600),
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
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF191928), Color(0xFF10101A)],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.accent.withValues(alpha: 0.28),
              ),
            )
          : null,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (_, __) => CustomPaint(
            size: Size.square(widget.size),
            painter: _DetailedExercisePainter(
              exerciseId: widget.exerciseId,
              t: _controller.value,
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailedExercisePainter extends CustomPainter {
  final String exerciseId;
  final double t;

  _DetailedExercisePainter({required this.exerciseId, required this.t});

  // Smooth 0 -> 1 -> 0 easing
  double get _pingPong => 0.5 - 0.5 * math.cos(t * 2 * math.pi);

  // Smooth -1 -> +1 -> -1
  double get _sine => math.sin(t * 2 * math.pi);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final floorY = h * 0.80;

    final isStanding = switch (exerciseId) {
      'woodchoppers' || 'high-knees' || 'jumping-jacks' => true,
      _ => false,
    };

    // Subtle radial spotlight behind athlete
    final bgGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.accent.withValues(alpha: 0.10),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(
        center: Offset(w * 0.5, h * 0.48),
        radius: w * 0.45,
      ));
    canvas.drawRect(Offset.zero & size, bgGlow);

    // Ground / Exercise Mat
    final floorPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.14)
      ..strokeWidth = math.max(1.2, w * 0.012)
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(w * 0.08, floorY),
      Offset(w * 0.92, floorY),
      floorPaint,
    );

    if (!isStanding) {
      // Sleek yoga mat
      final matRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.11, floorY - h * 0.022, w * 0.78, h * 0.026),
        Radius.circular(w * 0.015),
      );
      canvas.drawRRect(
        matRect,
        Paint()..color = AppColors.accent.withValues(alpha: 0.22),
      );
    }

    // Palette for athlete
    const skinMain = Color(0xFFE8EAFA);
    const skinBack = Color(0xFF9EA2C0);
    const shortsColor = Color(0xFF2B2E4A);
    const shoeColor = AppColors.accent;
    const topColor = Color(0xFF3A3F66);

    // Helper: draw tapered anatomical capsule limb
    void drawLimb(
      Offset a,
      Offset b,
      double rA,
      double rB,
      Color color,
    ) {
      final dx = b.dx - a.dx;
      final dy = b.dy - a.dy;
      final len = math.sqrt(dx * dx + dy * dy);
      if (len < 0.001) return;
      final nx = -dy / len;
      final ny = dx / len;

      final path = Path()
        ..moveTo(a.dx + nx * rA, a.dy + ny * rA)
        ..lineTo(b.dx + nx * rB, b.dy + ny * rB)
        ..arcToPoint(
          Offset(b.dx - nx * rB, b.dy - ny * rB),
          radius: Radius.circular(rB),
          clockwise: true,
        )
        ..lineTo(a.dx - nx * rA, a.dy - ny * rA)
        ..arcToPoint(
          Offset(a.dx + nx * rA, a.dy + ny * rA),
          radius: Radius.circular(rA),
          clockwise: true,
        )
        ..close();

      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.fill;
      canvas.drawPath(path, paint);
    }

    // Helper: 2-segment leg with thigh, shin, and sneaker
    void drawLeg(
      Offset hip,
      Offset knee,
      Offset ankle, {
      bool isBack = false,
      double footAngle = 0,
    }) {
      final thighC = isBack ? shortsColor.withValues(alpha: 0.7) : shortsColor;
      final calfC = isBack ? skinBack : skinMain;
      final shoeC = isBack ? shoeColor.withValues(alpha: 0.65) : shoeColor;

      drawLimb(hip, knee, w * 0.036, w * 0.027, thighC);
      drawLimb(knee, ankle, w * 0.026, w * 0.017, calfC);

      // Sneaker
      final toe = Offset(
        ankle.dx + math.cos(footAngle) * w * 0.055,
        ankle.dy + math.sin(footAngle) * w * 0.055,
      );
      drawLimb(ankle, toe, w * 0.019, w * 0.013, shoeC);
    }

    // Helper: 2-segment arm with upper arm, forearm, and hand
    void drawArm(
      Offset shoulder,
      Offset elbow,
      Offset wrist, {
      bool isBack = false,
    }) {
      final upperC = isBack ? skinBack : skinMain;
      final foreC = isBack ? skinBack : skinMain;
      drawLimb(shoulder, elbow, w * 0.024, w * 0.019, upperC);
      drawLimb(elbow, wrist, w * 0.019, w * 0.014, foreC);
      canvas.drawCircle(wrist, w * 0.016, Paint()..color = foreC);
    }

    // Helper: athletic torso with core engagement glow
    void drawTorso(
      Offset hip,
      Offset shoulder, {
      double coreGlow = 0.4,
      double hipR = 0.042,
      double shoulderR = 0.050,
    }) {
      // Lower pelvis/shorts
      final mid = Offset.lerp(hip, shoulder, 0.35)!;
      drawLimb(hip, mid, w * hipR, w * (hipR * 0.95), shortsColor);
      // Upper torso/shirt
      drawLimb(mid, shoulder, w * (hipR * 0.95), w * shoulderR, topColor);

      // Glowing core indicator at midsection
      if (coreGlow > 0.05) {
        final coreCenter = Offset.lerp(hip, shoulder, 0.38)!;
        canvas.drawCircle(
          coreCenter,
          w * 0.048,
          Paint()
            ..color = AppColors.accent.withValues(alpha: 0.35 * coreGlow)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.03),
        );
        canvas.drawCircle(
          coreCenter,
          w * 0.018,
          Paint()..color = AppColors.accent.withValues(alpha: 0.85 * coreGlow),
        );
      }
    }

    // Helper: neck + head with subtle headband accent
    void drawHead(Offset shoulder, Offset headCenter) {
      drawLimb(shoulder, headCenter, w * 0.020, w * 0.018, skinMain);
      canvas.drawCircle(headCenter, w * 0.056, Paint()..color = skinMain);
      canvas.drawCircle(
        headCenter,
        w * 0.056,
        Paint()
          ..color = AppColors.accent.withValues(alpha: 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.012,
      );
    }

    // Helper: directional motion arc
    void drawMotionArrow(Offset from, Offset to) {
      final paint = Paint()
        ..color = AppColors.accent.withValues(alpha: 0.55)
        ..strokeWidth = math.max(1.2, w * 0.013)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      final mid = Offset(
        (from.dx + to.dx) / 2,
        (from.dy + to.dy) / 2 - h * 0.04,
      );
      final path = Path()
        ..moveTo(from.dx, from.dy)
        ..quadraticBezierTo(mid.dx, mid.dy, to.dx, to.dy);
      canvas.drawPath(path, paint);
    }

    final p = _pingPong;
    final s = _sine;
    final matTop = floorY - h * 0.025;

    switch (exerciseId) {
      case 'crunches':
        final curl = p * 0.60;
        final hip = Offset(w * 0.43, matTop - h * 0.032);
        final knee = Offset(w * 0.62, matTop - h * 0.21);
        final ankle = Offset(w * 0.74, matTop - h * 0.015);
        final torsoLen = w * 0.23;
        final shoulder = Offset(
          hip.dx - torsoLen * math.cos(curl),
          hip.dy - torsoLen * math.sin(curl),
        );
        final headC = Offset(
          shoulder.dx - w * 0.08 * math.cos(curl + 0.35),
          shoulder.dy - w * 0.08 * math.sin(curl + 0.35),
        );
        final elbow = Offset(shoulder.dx + w * 0.03, shoulder.dy - h * 0.09);

        drawLeg(hip, knee, ankle, isBack: true, footAngle: 0.1);
        drawLeg(hip, knee, ankle, footAngle: 0.1);
        drawTorso(hip, shoulder, coreGlow: 0.3 + 0.7 * p);
        drawHead(shoulder, headC);
        drawArm(shoulder, elbow, headC);
        drawMotionArrow(
          Offset(w * 0.19, matTop - h * 0.15),
          Offset(w * 0.26, matTop - h * 0.27),
        );

      case 'bicycle-crunches':
        final hip = Offset(w * 0.44, matTop - h * 0.038);
        final twist = s;
        final shoulder = Offset(w * 0.24, matTop - h * 0.13);
        final headC = Offset(w * 0.17, matTop - h * 0.20);

        final extR = 0.5 + 0.5 * twist;
        final extL = 0.5 - 0.5 * twist;

        final rKnee = Offset(
          w * (0.48 + extR * 0.15),
          matTop - h * (0.21 - extR * 0.10),
        );
        final rAnkle = Offset(
          rKnee.dx + w * (0.11 + extR * 0.12),
          matTop - h * (0.19 - extR * 0.12),
        );

        final lKnee = Offset(
          w * (0.48 + extL * 0.15),
          matTop - h * (0.21 - extL * 0.10),
        );
        final lAnkle = Offset(
          lKnee.dx + w * (0.11 + extL * 0.12),
          matTop - h * (0.19 - extL * 0.12),
        );

        final elbowF = Offset(
          shoulder.dx + w * (0.08 + (1 - extR) * 0.10),
          shoulder.dy - h * 0.07,
        );
        final elbowB = Offset(
          shoulder.dx + w * (0.08 + (1 - extL) * 0.08),
          shoulder.dy - h * 0.05,
        );

        drawLeg(hip, lKnee, lAnkle, isBack: true, footAngle: -0.3);
        drawArm(shoulder, elbowB, headC, isBack: true);
        drawTorso(hip, shoulder, coreGlow: 0.7 + 0.3 * s.abs());
        drawHead(shoulder, headC);
        drawLeg(hip, rKnee, rAnkle, footAngle: -0.3);
        drawArm(shoulder, elbowF, headC);

      case 'russian-twists':
        final hip = Offset(w * 0.46, matTop - h * 0.036);
        final shoulder = Offset(w * 0.33, matTop - h * 0.25);
        final headC = Offset(w * 0.29, matTop - h * 0.34);
        final knee = Offset(w * 0.62, matTop - h * 0.20);
        final ankle = Offset(w * 0.74, matTop - h * 0.11);

        final twistX = s * w * 0.14;
        final twistY = s.abs() * h * 0.04;
        final elbowF = Offset(shoulder.dx + w * 0.06 + twistX * 0.5, shoulder.dy + h * 0.09);
        final hands = Offset(shoulder.dx + w * 0.11 + twistX, shoulder.dy + h * 0.11 + twistY);

        drawLeg(hip, knee, ankle, isBack: true, footAngle: -0.2);
        drawLeg(hip, knee, ankle, footAngle: -0.2);
        drawTorso(hip, shoulder, coreGlow: 0.5 + 0.5 * s.abs());
        drawHead(shoulder, headC);
        drawArm(shoulder, elbowF, hands);
        drawMotionArrow(
          Offset(w * 0.34, matTop - h * 0.10),
          Offset(w * 0.54, matTop - h * 0.10),
        );

      case 'mountain-climbers':
        final shoulder = Offset(w * 0.28, matTop - h * 0.26);
        final hand = Offset(w * 0.26, matTop);
        final elbow = Offset.lerp(shoulder, hand, 0.5)!;
        final hip = Offset(w * 0.54, matTop - h * 0.24);
        final headC = Offset(w * 0.20, matTop - h * 0.33);

        final dA = 0.5 + 0.5 * s;
        final dB = 0.5 - 0.5 * s;

        final kneeA = Offset(w * (0.68 - dA * 0.26), matTop - h * (0.12 + dA * 0.08));
        final ankleA = Offset(kneeA.dx + w * (0.14 - dA * 0.06), matTop - h * (dA * 0.07));
        final kneeB = Offset(w * (0.68 - dB * 0.26), matTop - h * (0.12 + dB * 0.08));
        final ankleB = Offset(kneeB.dx + w * (0.14 - dB * 0.06), matTop - h * (dB * 0.07));

        drawArm(shoulder, elbow, hand, isBack: true);
        drawLeg(hip, kneeB, ankleB, isBack: true, footAngle: 1.3);
        drawTorso(hip, shoulder, coreGlow: 0.75);
        drawHead(shoulder, headC);
        drawArm(shoulder, elbow, hand);
        drawLeg(hip, kneeA, ankleA, footAngle: 1.3);

      case 'plank':
        final breath = p * h * 0.012;
        final elbow = Offset(w * 0.27, matTop - h * 0.01);
        final hand = Offset(w * 0.37, matTop - h * 0.01);
        final shoulder = Offset(w * 0.27, matTop - h * 0.16 - breath);
        final hip = Offset(w * 0.54, matTop - h * 0.15 - breath);
        final knee = Offset(w * 0.68, matTop - h * 0.08);
        final ankle = Offset(w * 0.81, matTop - h * 0.02);
        final headC = Offset(w * 0.19, matTop - h * 0.22 - breath);

        drawArm(shoulder, elbow, hand, isBack: true);
        drawLeg(hip, knee, ankle, isBack: true, footAngle: 1.4);
        drawTorso(hip, shoulder, coreGlow: 0.55 + 0.45 * p);
        drawHead(shoulder, headC);
        drawArm(shoulder, elbow, hand);
        drawLeg(hip, knee, ankle, footAngle: 1.4);

      case 'side-plank':
        final lift = p * h * 0.035;
        final elbow = Offset(w * 0.27, matTop - h * 0.01);
        final handBottom = Offset(w * 0.36, matTop - h * 0.01);
        final shoulder = Offset(w * 0.27, matTop - h * 0.19 - lift);
        final hip = Offset(w * 0.54, matTop - h * 0.15 - lift);
        final knee = Offset(w * 0.67, matTop - h * 0.08 - lift * 0.5);
        final ankle = Offset(w * 0.80, matTop - h * 0.015);
        final headC = Offset(w * 0.20, matTop - h * 0.27 - lift);
        final topElbow = Offset(shoulder.dx + w * 0.02, shoulder.dy - h * 0.10);
        final topHand = Offset(shoulder.dx + w * 0.03, shoulder.dy - h * 0.19);

        drawArm(shoulder, elbow, handBottom);
        drawLeg(hip, knee, ankle, isBack: true, footAngle: 1.2);
        drawTorso(hip, shoulder, coreGlow: 0.5 + 0.5 * p);
        drawHead(shoulder, headC);
        drawLeg(hip, knee, ankle, footAngle: 1.2);
        drawArm(shoulder, topElbow, topHand);

      case 'leg-raises':
        final angle = 0.12 + p * 1.30;
        final hip = Offset(w * 0.44, matTop - h * 0.032);
        final shoulder = Offset(w * 0.22, matTop - h * 0.040);
        final headC = Offset(w * 0.15, matTop - h * 0.075);
        final thighLen = w * 0.19;
        final shinLen = w * 0.17;
        final knee = Offset(
          hip.dx + thighLen * math.cos(angle),
          hip.dy - thighLen * math.sin(angle),
        );
        final ankle = Offset(
          knee.dx + shinLen * math.cos(angle - 0.06),
          knee.dy - shinLen * math.sin(angle - 0.06),
        );
        final elbow = Offset(w * 0.31, matTop - h * 0.015);
        final hand = Offset(w * 0.42, matTop - h * 0.012);

        drawLeg(hip, knee, ankle, isBack: true, footAngle: -angle + 1.2);
        drawTorso(hip, shoulder, coreGlow: 0.4 + 0.6 * p);
        drawHead(shoulder, headC);
        drawLeg(hip, knee, ankle, footAngle: -angle + 1.2);
        drawArm(shoulder, elbow, hand);
        drawMotionArrow(
          Offset(w * 0.78, matTop - h * 0.08),
          Offset(w * 0.56, matTop - h * 0.34),
        );

      case 'flutter-kicks':
        final hip = Offset(w * 0.44, matTop - h * 0.035);
        final shoulder = Offset(w * 0.23, matTop - h * 0.055);
        final headC = Offset(w * 0.16, matTop - h * 0.10);
        final a1 = 0.20 + s * 0.15;
        final a2 = 0.20 - s * 0.15;

        final k1 = Offset(hip.dx + w * 0.18 * math.cos(a1), hip.dy - w * 0.18 * math.sin(a1));
        final f1 = Offset(k1.dx + w * 0.17 * math.cos(a1), k1.dy - w * 0.17 * math.sin(a1));
        final k2 = Offset(hip.dx + w * 0.18 * math.cos(a2), hip.dy - w * 0.18 * math.sin(a2));
        final f2 = Offset(k2.dx + w * 0.17 * math.cos(a2), k2.dy - w * 0.17 * math.sin(a2));
        final hand = Offset(w * 0.43, matTop - h * 0.015);

        drawLeg(hip, k2, f2, isBack: true, footAngle: 0.5);
        drawTorso(hip, shoulder, coreGlow: 0.75);
        drawHead(shoulder, headC);
        drawLeg(hip, k1, f1, footAngle: 0.5);
        drawArm(shoulder, Offset(w * 0.33, matTop - h * 0.018), hand);

      case 'dead-bug':
        final hip = Offset(w * 0.46, matTop - h * 0.035);
        final shoulder = Offset(w * 0.26, matTop - h * 0.038);
        final headC = Offset(w * 0.18, matTop - h * 0.078);

        final sKnee = Offset(w * 0.48, matTop - h * 0.20);
        final sAnkle = Offset(w * 0.62, matTop - h * 0.20);
        final sElbow = Offset(shoulder.dx, shoulder.dy - h * 0.11);
        final sHand = Offset(shoulder.dx, shoulder.dy - h * 0.22);

        final mKnee = Offset(
          w * (0.48 + p * 0.14),
          matTop - h * (0.20 - p * 0.13),
        );
        final mAnkle = Offset(
          mKnee.dx + w * (0.14 + p * 0.04),
          matTop - h * (0.20 - p * 0.15),
        );
        final mElbow = Offset(
          shoulder.dx - p * w * 0.08,
          shoulder.dy - (1 - p) * h * 0.11 - p * h * 0.02,
        );
        final mHand = Offset(
          shoulder.dx - p * w * 0.16,
          shoulder.dy - (1 - p) * h * 0.22 - p * h * 0.02,
        );

        drawLeg(hip, sKnee, sAnkle, isBack: true, footAngle: -0.3);
        drawArm(shoulder, sElbow, sHand, isBack: true);
        drawTorso(hip, shoulder, coreGlow: 0.4 + 0.5 * p);
        drawHead(shoulder, headC);
        drawLeg(hip, mKnee, mAnkle, footAngle: -0.2);
        drawArm(shoulder, mElbow, mHand);

      case 'heel-touches':
        final hip = Offset(w * 0.44, matTop - h * 0.032);
        final knee = Offset(w * 0.62, matTop - h * 0.20);
        final ankle = Offset(w * 0.74, matTop - h * 0.015);
        final shoulder = Offset(w * 0.25, matTop - h * 0.095);
        final headC = Offset(w * 0.18, matTop - h * 0.155);
        final reach = Offset(w * (0.52 + s * 0.18), matTop - h * 0.035);
        final elbow = Offset.lerp(shoulder, reach, 0.5)!;

        drawLeg(hip, knee, ankle, isBack: true, footAngle: 0.1);
        drawLeg(hip, knee, ankle, footAngle: 0.1);
        drawTorso(hip, shoulder, coreGlow: 0.55 + 0.45 * s.abs());
        drawHead(shoulder, headC);
        drawArm(shoulder, elbow, reach);

      case 'woodchoppers':
        final hip = Offset(w * 0.50, floorY - h * 0.26);
        final kneeL = Offset(w * 0.41, floorY - h * 0.13);
        final footL = Offset(w * 0.37, floorY - h * 0.01);
        final kneeR = Offset(w * 0.59, floorY - h * 0.13);
        final footR = Offset(w * 0.63, floorY - h * 0.01);
        final shoulder = Offset(w * (0.50 + (0.5 - p) * 0.08), floorY - h * 0.46);
        final headC = Offset(shoulder.dx, shoulder.dy - h * 0.09);
        final hands = Offset(
          w * (0.50 + (0.5 - p) * 0.36),
          floorY - h * (0.20 + (1 - p) * 0.36),
        );
        final elbow = Offset.lerp(shoulder, hands, 0.55)!;

        drawLeg(hip, kneeL, footL, isBack: true, footAngle: math.pi - 0.1);
        drawLeg(hip, kneeR, footR, footAngle: 0.1);
        drawTorso(hip, shoulder, coreGlow: 0.5 + 0.5 * p);
        drawHead(shoulder, headC);
        drawArm(shoulder, elbow, hands, isBack: true);
        drawArm(shoulder, elbow, hands);
        drawMotionArrow(
          Offset(w * 0.68, floorY - h * 0.52),
          Offset(w * 0.32, floorY - h * 0.22),
        );

      case 'burpees':
        if (t < 0.22 || (t >= 0.65 && t < 0.84)) {
          final hip = Offset(w * 0.52, matTop - h * 0.15);
          final knee = Offset(w * 0.42, matTop - h * 0.10);
          final foot = Offset(w * 0.48, matTop - h * 0.01);
          final shoulder = Offset(w * 0.42, matTop - h * 0.29);
          final headC = Offset(w * 0.38, matTop - h * 0.37);
          final hand = Offset(w * 0.34, matTop - h * 0.01);
          drawLeg(hip, knee, foot, isBack: true, footAngle: math.pi);
          drawLeg(hip, knee, foot, footAngle: math.pi);
          drawTorso(hip, shoulder, coreGlow: 0.7);
          drawHead(shoulder, headC);
          drawArm(shoulder, Offset.lerp(shoulder, hand, 0.5)!, hand);
        } else if (t >= 0.22 && t < 0.65) {
          final shoulder = Offset(w * 0.28, matTop - h * 0.25);
          final hand = Offset(w * 0.27, matTop - h * 0.01);
          final hip = Offset(w * 0.55, matTop - h * 0.22);
          final knee = Offset(w * 0.68, matTop - h * 0.11);
          final foot = Offset(w * 0.81, matTop - h * 0.015);
          final headC = Offset(w * 0.20, matTop - h * 0.32);
          drawArm(shoulder, Offset.lerp(shoulder, hand, 0.5)!, hand, isBack: true);
          drawLeg(hip, knee, foot, isBack: true, footAngle: 1.4);
          drawTorso(hip, shoulder, coreGlow: 0.85);
          drawHead(shoulder, headC);
          drawArm(shoulder, Offset.lerp(shoulder, hand, 0.5)!, hand);
          drawLeg(hip, knee, foot, footAngle: 1.4);
        } else {
          final jump = h * 0.10;
          final hip = Offset(w * 0.50, matTop - h * 0.28 - jump);
          final knee = Offset(w * 0.50, matTop - h * 0.14 - jump);
          final foot = Offset(w * 0.50, matTop - h * 0.01 - jump);
          final shoulder = Offset(w * 0.50, matTop - h * 0.48 - jump);
          final headC = Offset(w * 0.50, matTop - h * 0.57 - jump);
          final handL = Offset(w * 0.41, headC.dy - h * 0.08);
          final handR = Offset(w * 0.59, headC.dy - h * 0.08);
          drawLeg(hip, knee, foot, isBack: true, footAngle: 0.3);
          drawLeg(hip, knee, foot, footAngle: 0.3);
          drawTorso(hip, shoulder, coreGlow: 0.9);
          drawHead(shoulder, headC);
          drawArm(shoulder, Offset.lerp(shoulder, handL, 0.5)!, handL, isBack: true);
          drawArm(shoulder, Offset.lerp(shoulder, handR, 0.5)!, handR);
        }

      case 'high-knees':
        final hip = Offset(w * 0.50, floorY - h * 0.27);
        final shoulder = Offset(w * 0.50, floorY - h * 0.48);
        final headC = Offset(w * 0.50, floorY - h * 0.57);
        final lA = 0.5 + 0.5 * s;
        final lB = 0.5 - 0.5 * s;

        final kneeA = Offset(w * 0.57, floorY - h * (0.14 + lA * 0.16));
        final ankleA = Offset(w * 0.55, floorY - h * (0.01 + lA * 0.14));
        final kneeB = Offset(w * 0.44, floorY - h * (0.14 + lB * 0.16));
        final ankleB = Offset(w * 0.44, floorY - h * (0.01 + lB * 0.14));

        final elbowA = Offset(w * 0.41, shoulder.dy + h * 0.10);
        final handA = Offset(w * 0.38, shoulder.dy + h * (0.14 - lA * 0.12));
        final elbowB = Offset(w * 0.59, shoulder.dy + h * 0.10);
        final handB = Offset(w * 0.62, shoulder.dy + h * (0.14 - lB * 0.12));

        drawLeg(hip, kneeB, ankleB, isBack: true, footAngle: 0.1);
        drawArm(shoulder, elbowA, handA, isBack: true);
        drawTorso(hip, shoulder, coreGlow: 0.7);
        drawHead(shoulder, headC);
        drawLeg(hip, kneeA, ankleA, footAngle: 0.1);
        drawArm(shoulder, elbowB, handB);

      case 'plank-hip-dips':
        final dip = s * h * 0.065;
        final elbow = Offset(w * 0.27, matTop - h * 0.01);
        final hand = Offset(w * 0.37, matTop - h * 0.01);
        final shoulder = Offset(w * 0.27, matTop - h * 0.16);
        final hip = Offset(w * 0.54, matTop - h * 0.14 + dip);
        final knee = Offset(w * 0.68, matTop - h * 0.08 + dip * 0.4);
        final ankle = Offset(w * 0.81, matTop - h * 0.02);
        final headC = Offset(w * 0.19, matTop - h * 0.22);

        drawArm(shoulder, elbow, hand, isBack: true);
        drawLeg(hip, knee, ankle, isBack: true, footAngle: 1.4);
        drawTorso(hip, shoulder, coreGlow: 0.5 + 0.5 * s.abs());
        drawHead(shoulder, headC);
        drawArm(shoulder, elbow, hand);
        drawLeg(hip, knee, ankle, footAngle: 1.4);
        drawMotionArrow(
          Offset(w * 0.54, matTop - h * 0.24),
          Offset(w * 0.54, matTop - h * 0.06),
        );

      case 'reverse-crunches':
        final curl = p;
        final shoulder = Offset(w * 0.24, matTop - h * 0.036);
        final headC = Offset(w * 0.17, matTop - h * 0.075);
        final hip = Offset(w * 0.46, matTop - h * (0.036 + curl * 0.11));
        final knee = Offset(w * (0.58 - curl * 0.20), matTop - h * (0.20 + curl * 0.08));
        final ankle = Offset(knee.dx + w * 0.10, knee.dy + h * 0.08);
        final hand = Offset(w * 0.42, matTop - h * 0.015);

        drawLeg(hip, knee, ankle, isBack: true, footAngle: 0.4);
        drawTorso(hip, shoulder, coreGlow: 0.35 + 0.65 * curl);
        drawHead(shoulder, headC);
        drawLeg(hip, knee, ankle, footAngle: 0.4);
        drawArm(shoulder, Offset(w * 0.33, matTop - h * 0.018), hand);

      case 'toe-touches':
        final reach = p;
        final hip = Offset(w * 0.46, matTop - h * 0.035);
        final knee = Offset(w * 0.47, matTop - h * 0.22);
        final ankle = Offset(w * 0.48, matTop - h * 0.40);
        final shoulder = Offset(
          w * (0.24 + reach * 0.11),
          matTop - h * (0.04 + reach * 0.17),
        );
        final headC = Offset(shoulder.dx - w * 0.06, shoulder.dy - h * 0.065);
        final hand = Offset(
          w * (0.31 + reach * 0.16),
          matTop - h * (0.23 + reach * 0.16),
        );
        final elbow = Offset.lerp(shoulder, hand, 0.5)!;

        drawLeg(hip, knee, ankle, isBack: true, footAngle: -0.2);
        drawLeg(hip, knee, ankle, footAngle: -0.2);
        drawTorso(hip, shoulder, coreGlow: 0.4 + 0.6 * reach);
        drawHead(shoulder, headC);
        drawArm(shoulder, elbow, hand);

      case 'v-ups':
        final v = p;
        final hip = Offset(w * 0.48, matTop - h * 0.035);
        final shoulder = Offset(
          w * (0.23 + v * 0.14),
          matTop - h * (0.04 + v * 0.24),
        );
        final headC = Offset(shoulder.dx - w * 0.055, shoulder.dy - h * 0.065);
        final knee = Offset(
          w * (0.63 - v * 0.08),
          matTop - h * (0.035 + v * 0.15),
        );
        final ankle = Offset(
          w * (0.78 - v * 0.16),
          matTop - h * (0.035 + v * 0.29),
        );
        final hand = Offset(
          shoulder.dx + w * (v * 0.20 - (1 - v) * 0.13),
          shoulder.dy - h * (v * 0.03),
        );
        final elbow = Offset.lerp(shoulder, hand, 0.5)!;

        drawLeg(hip, knee, ankle, isBack: true, footAngle: -0.4);
        drawLeg(hip, knee, ankle, footAngle: -0.4);
        drawTorso(hip, shoulder, coreGlow: 0.35 + 0.65 * v);
        drawHead(shoulder, headC);
        drawArm(shoulder, elbow, hand);

      case 'jumping-jacks':
        final spread = p;
        final jump = spread * h * 0.045;
        final hip = Offset(w * 0.50, floorY - h * 0.27 - jump);
        final shoulder = Offset(w * 0.50, floorY - h * 0.48 - jump);
        final headC = Offset(w * 0.50, floorY - h * 0.57 - jump);

        final kneeL = Offset(w * (0.47 - spread * 0.07), floorY - h * 0.14 - jump);
        final footL = Offset(w * (0.45 - spread * 0.14), floorY - h * 0.01 - jump);
        final kneeR = Offset(w * (0.53 + spread * 0.07), floorY - h * 0.14 - jump);
        final footR = Offset(w * (0.55 + spread * 0.14), floorY - h * 0.01 - jump);

        final armAngle = -math.pi * 0.45 + spread * math.pi * 0.85;
        final armLen = w * 0.19;
        final handL = Offset(
          shoulder.dx - w * 0.04 - armLen * math.cos(armAngle),
          shoulder.dy - armLen * math.sin(armAngle),
        );
        final handR = Offset(
          shoulder.dx + w * 0.04 + armLen * math.cos(armAngle),
          shoulder.dy - armLen * math.sin(armAngle),
        );

        drawLeg(hip, kneeL, footL, isBack: true, footAngle: math.pi - 0.1);
        drawLeg(hip, kneeR, footR, footAngle: 0.1);
        drawTorso(hip, shoulder, coreGlow: 0.6);
        drawHead(shoulder, headC);
        drawArm(shoulder, Offset.lerp(shoulder, handL, 0.5)!, handL, isBack: true);
        drawArm(shoulder, Offset.lerp(shoulder, handR, 0.5)!, handR);

      default:
        final hip = Offset(w * 0.50, floorY - h * 0.27);
        final shoulder = Offset(w * 0.50, floorY - h * 0.48);
        drawLeg(hip, Offset(w * 0.45, floorY - h * 0.14), Offset(w * 0.44, floorY));
        drawLeg(hip, Offset(w * 0.55, floorY - h * 0.14), Offset(w * 0.56, floorY));
        drawTorso(hip, shoulder);
        drawHead(shoulder, Offset(w * 0.50, floorY - h * 0.57));
    }
  }

  @override
  bool shouldRepaint(covariant _DetailedExercisePainter oldDelegate) =>
      oldDelegate.t != t || oldDelegate.exerciseId != exerciseId;
}
