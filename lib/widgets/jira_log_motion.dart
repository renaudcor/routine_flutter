import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// Overlay motion design joué après un log de temps Jira.
class JiraLogMotionOverlay extends StatefulWidget {
  const JiraLogMotionOverlay({
    super.key,
    required this.burstId,
    required this.label,
  });

  final int burstId;
  final String label;

  @override
  State<JiraLogMotionOverlay> createState() => _JiraLogMotionOverlayState();
}

class _JiraLogMotionOverlayState extends State<JiraLogMotionOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _play;

  @override
  void initState() {
    super.initState();
    _play = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1680),
    );
  }

  @override
  void dispose() {
    _play.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant JiraLogMotionOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.burstId != 0 && widget.burstId != oldWidget.burstId) {
      _play.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _play,
        builder: (context, _) {
          final t = _play.value;
          if (t <= 0 || t >= 1) return const SizedBox.expand();
          final veil = _seg(t, 0, 0.18) * (1 - _seg(t, 0.72, 1));
          final pop = Curves.elasticOut.transform(_seg(t, 0.12, 0.62));
          final labelFade = (1 - _seg(t, 0.78, 1)).clamp(0.0, 1.0);
          return Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(color: AppColors.bg.withValues(alpha: 0.55 * veil)),
              CustomPaint(painter: _LogMotionPainter(t: t)),
              Center(
                child: Opacity(
                  opacity: labelFade,
                  child: Transform.scale(
                    scale: 0.55 + 0.45 * pop,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 118),
                        Text(
                          widget.label,
                          style: AppText.display(
                            fontSize: 42,
                            fontWeight: FontWeight.w700,
                            color: AppColors.accent,
                            letterSpacing: 0.6,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          S.of(context).timeSaved,
                          style: AppText.outfit(
                            fontSize: 13,
                            letterSpacing: 2.4,
                            color: AppColors.ink.withValues(alpha: 0.72),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _LogMotionPainter extends CustomPainter {
  const _LogMotionPainter({required this.t});

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2 - 18);
    final bloom = _seg(t, 0.0, 0.28) * (1 - _seg(t, 0.55, 0.92));
    final ringT = _seg(t, 0.02, 0.62);
    final particleT = _seg(t, 0.08, 0.88);
    final clockT = _seg(t, 0.06, 0.5);
    final checkT = _seg(t, 0.42, 0.7);
    final fade = 1 - _seg(t, 0.78, 1);

    final glow = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.accent.withValues(alpha: 0.38 * bloom),
          AppColors.accent.withValues(alpha: 0.08 * bloom),
          Colors.transparent,
        ],
        stops: const [0, 0.38, 1],
      ).createShader(Rect.fromCircle(center: c, radius: 210));
    canvas.drawCircle(c, 210, glow);

    for (var i = 0; i < 4; i++) {
      final delay = i * 0.12;
      final local = ((ringT - delay) / (1 - delay)).clamp(0.0, 1.0);
      if (local <= 0) continue;
      final r = 28 + local * (92 + i * 18);
      final alpha = (1 - local) * 0.85 * fade;
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..color = AppColors.accent.withValues(alpha: alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = (5 - i).clamp(1.2, 5).toDouble() * (1 - local * 0.7),
      );
    }

    final clockAppear = Curves.easeOutBack.transform(clockT).clamp(0.0, 1.2);
    final clockR = 46 * clockAppear;
    if (clockR > 2) {
      canvas.drawCircle(
        c,
        clockR,
        Paint()
          ..color = AppColors.card.withValues(alpha: 0.88 * fade)
          ..style = PaintingStyle.fill,
      );
      canvas.drawCircle(
        c,
        clockR,
        Paint()
          ..color = AppColors.accent.withValues(alpha: 0.95 * fade)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4,
      );

      final sweep = 1.15 + clockT * math.pi * 1.65;
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: clockR - 6),
        -math.pi / 2,
        sweep,
        false,
        Paint()
          ..color = AppColors.accent.withValues(alpha: 0.55 * fade)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 3.2,
      );

      for (var i = 0; i < 12; i++) {
        final a = -math.pi / 2 + i * math.pi / 6;
        final inner = clockR * 0.72;
        final outer = clockR * 0.88;
        canvas.drawLine(
          c + Offset(math.cos(a) * inner, math.sin(a) * inner),
          c + Offset(math.cos(a) * outer, math.sin(a) * outer),
          Paint()
            ..color = AppColors.ink.withValues(alpha: 0.55 * fade)
            ..strokeWidth = i % 3 == 0 ? 2.2 : 1.1
            ..strokeCap = StrokeCap.round,
        );
      }

      final minute = -math.pi / 2 + clockT * math.pi * 1.8;
      final hour = -math.pi / 2 + 0.55 + clockT * 0.55;
      canvas.drawLine(
        c,
        c +
            Offset(
              math.cos(hour) * clockR * 0.42,
              math.sin(hour) * clockR * 0.42,
            ),
        Paint()
          ..color = AppColors.ink.withValues(alpha: fade)
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawLine(
        c,
        c +
            Offset(
              math.cos(minute) * clockR * 0.62,
              math.sin(minute) * clockR * 0.62,
            ),
        Paint()
          ..color = AppColors.accent.withValues(alpha: fade)
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawCircle(
        c,
        3.2,
        Paint()..color = AppColors.accent.withValues(alpha: fade),
      );
    }

    final check = Curves.easeOutCubic.transform(checkT);
    if (check > 0) {
      final path = Path()
        ..moveTo(c.dx - 14, c.dy + 68)
        ..lineTo(c.dx - 3, c.dy + 80)
        ..lineTo(c.dx + 18, c.dy + 56);
      final metrics = path.computeMetrics();
      if (metrics.isNotEmpty) {
        final metric = metrics.first;
        final drawn = metric.extractPath(0, metric.length * check);
        canvas.drawPath(
          drawn,
          Paint()
            ..color = AppColors.accent.withValues(alpha: fade)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round,
        );
      }
    }

    final rnd = math.Random(42);
    for (var i = 0; i < 28; i++) {
      final seed = rnd.nextDouble();
      final angle = seed * math.pi * 2 + t * (0.4 + seed);
      final launch = _seg(particleT, seed * 0.18, 0.55 + seed * 0.35);
      if (launch <= 0) continue;
      final dist = 54 + launch * (120 + seed * 90);
      final p = c + Offset(math.cos(angle) * dist, math.sin(angle) * dist);
      final alpha = (1 - launch) * fade * 0.95;
      final accent = seed > 0.72
          ? AppColors.outlineRetroIn
          : seed > 0.4
          ? AppColors.accent
          : AppColors.ink;
      final paint = Paint()..color = accent.withValues(alpha: alpha);
      if (i.isEven) {
        canvas.save();
        canvas.translate(p.dx, p.dy);
        canvas.rotate(angle + launch * 3);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: 7 + seed * 8,
              height: 3.2,
            ),
            const Radius.circular(2),
          ),
          paint,
        );
        canvas.restore();
      } else {
        canvas.drawCircle(p, 2.2 + (1 - launch) * 2.8, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LogMotionPainter oldDelegate) =>
      oldDelegate.t != t;
}

double _seg(double t, double a, double b) {
  if (b <= a) return t >= b ? 1 : 0;
  return ((t - a) / (b - a)).clamp(0.0, 1.0);
}
