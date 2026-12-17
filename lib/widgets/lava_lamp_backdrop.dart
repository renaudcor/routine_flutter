import 'dart:math' as math;

import 'package:flutter/material.dart';

class LavaLampBackdrop extends StatefulWidget {
  const LavaLampBackdrop({super.key, required this.color});

  final Color color;

  @override
  State<LavaLampBackdrop> createState() => _LavaLampBackdropState();
}

class _LavaLampBackdropState extends State<LavaLampBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock;

  @override
  void initState() {
    super.initState();
    _clock = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 36),
    )..repeat();
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _clock,
          builder: (context, _) => CustomPaint(
            painter: _LavaPainter(t: _clock.value, color: widget.color),
          ),
        ),
      ),
    );
  }
}

class _LavaPainter extends CustomPainter {
  _LavaPainter({required this.t, required this.color});

  final double t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final paint = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 34);
    final w = size.width;
    final h = size.height;
    final r = size.shortestSide;
    final hsl = HSLColor.fromColor(color);

    Color blobColor(double hueShift, double lightness, double alpha) {
      return hsl
          .withHue((hsl.hue + hueShift) % 360)
          .withLightness(lightness.clamp(0.15, 0.85))
          .toColor()
          .withValues(alpha: alpha);
    }

    void blob(double nx, double ny, double scale, Color c) {
      paint.color = c;
      canvas.drawCircle(Offset(nx * w, ny * h), r * scale, paint);
    }

    final a = t * math.pi * 2;
    blob(
      0.30 + 0.10 * math.sin(a),
      0.72 - 0.42 * _rise(a),
      0.42,
      blobColor(0, hsl.lightness, 0.12),
    );
    blob(
      0.68 + 0.08 * math.sin(a + 1.7),
      0.22 + 0.48 * _rise(a + 2.1),
      0.34,
      blobColor(18, (hsl.lightness * 0.75).clamp(0.2, 0.7), 0.09),
    );
    blob(
      0.52 + 0.14 * math.sin(a * 0.5 + 0.6),
      0.48 + 0.22 * math.sin(a + 3.4),
      0.26,
      blobColor(-12, (hsl.lightness + 0.12).clamp(0.2, 0.8), 0.06),
    );
    blob(
      0.18 + 0.06 * math.cos(a + 4.2),
      0.38 + 0.28 * _rise(a + 5.0),
      0.22,
      blobColor(32, hsl.lightness * 0.65, 0.07),
    );
  }

  double _rise(double angle) => 0.5 + 0.5 * math.sin(angle);

  @override
  bool shouldRepaint(covariant _LavaPainter oldDelegate) =>
      oldDelegate.t != t || oldDelegate.color != color;
}
