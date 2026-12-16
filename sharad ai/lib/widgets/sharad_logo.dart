import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';

class SharadLogo extends StatefulWidget {
  final double size;
  final bool animate;

  const SharadLogo({
    super.key,
    this.size = 44,
    this.animate = false,
  });

  @override
  State<SharadLogo> createState() => _SharadLogoState();
}

class _SharadLogoState extends State<SharadLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    );
    if (widget.animate) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant SharadLogo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.animate && _controller.isAnimating) {
      _controller.stop();
    }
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
        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: CustomPaint(
            painter: _PanditAstroLogoPainter(
              rotation: widget.animate ? _controller.value * 2 * math.pi : 0,
            ),
          ),
        );
      },
    );
  }
}

class _PanditAstroLogoPainter extends CustomPainter {
  final double rotation;

  const _PanditAstroLogoPainter({required this.rotation});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;

    // Cosmic dark backdrop circle
    final bgPaint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFF282040), Color(0xFF10131F)],
      ).createShader(Rect.fromCircle(center: center, radius: r));
    canvas.drawCircle(center, r, bgPaint);

    // Outer Astro Chakra ring + 12 zodiac ticks (rotating gently when animated)
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);

    final chakraPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.06
      ..shader = const SweepGradient(
        colors: [
          AppConstants.saffronGold,
          AppConstants.geminiBlue,
          AppConstants.geminiPurple,
          AppConstants.saffronGold,
        ],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: r * 0.85));
    canvas.drawCircle(Offset.zero, r * 0.85, chakraPaint);

    final tickPaint = Paint()
      ..color = AppConstants.sacredGold.withValues(alpha: 0.9)
      ..strokeWidth = r * 0.045
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 12; i++) {
      final a = i * (math.pi / 6);
      final p1 = Offset(math.cos(a) * r * 0.74, math.sin(a) * r * 0.74);
      final p2 = Offset(math.cos(a) * r * 0.93, math.sin(a) * r * 0.93);
      canvas.drawLine(p1, p2, tickPaint);
    }
    canvas.restore();

    // Inner Gemini 4-point star sparkle
    final starRadius = r * 0.56;
    final starPath = Path()
      ..moveTo(center.dx, center.dy - starRadius)
      ..quadraticBezierTo(
        center.dx,
        center.dy,
        center.dx + starRadius,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx,
        center.dy,
        center.dx,
        center.dy + starRadius,
      )
      ..quadraticBezierTo(
        center.dx,
        center.dy,
        center.dx - starRadius,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx,
        center.dy,
        center.dx,
        center.dy - starRadius,
      )
      ..close();

    final starPaint = Paint()
      ..shader = AppConstants.geminiAstroGradient.createShader(
        Rect.fromCircle(center: center, radius: starRadius),
      );
    canvas.drawPath(starPath, starPaint);

    // Pandit Ji Sacred Tripundra (3 horizontal chandan lines) + Kumkum Tilak Bindu
    final chandanPaint = Paint()
      ..color = const Color(0xFFFFF8E7)
      ..strokeWidth = r * 0.055
      ..strokeCap = StrokeCap.round;

    final halfW = r * 0.18;
    for (final yOff in [-0.14, -0.05, 0.04]) {
      final y = center.dy + r * yOff;
      canvas.drawLine(
        Offset(center.dx - halfW, y),
        Offset(center.dx + halfW, y),
        chandanPaint,
      );
    }

    final tilakPaint = Paint()..color = AppConstants.tilakRed;
    canvas.drawCircle(
      Offset(center.dx, center.dy + r * 0.14),
      r * 0.075,
      tilakPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _PanditAstroLogoPainter oldDelegate) {
    return oldDelegate.rotation != rotation;
  }
}
