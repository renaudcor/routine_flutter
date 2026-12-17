import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/calendar_task.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

class CalendarTaskCard extends StatefulWidget {
  const CalendarTaskCard({
    super.key,
    required this.task,
    required this.done,
    required this.onToggle,
    required this.onEdit,
    required this.onSecondary,
    this.dragHandle,
  });

  final CalendarTask task;
  final bool done;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final GestureTapDownCallback onSecondary;
  final Widget? dragHandle;

  @override
  State<CalendarTaskCard> createState() => _CalendarTaskCardState();
}

class _CalendarTaskCardState extends State<CalendarTaskCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _burst;
  late final Animation<double> _pop;

  @override
  void initState() {
    super.initState();
    _burst = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _pop = CurvedAnimation(parent: _burst, curve: Curves.easeOutBack);
  }

  @override
  void didUpdateWidget(covariant CalendarTaskCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.done && widget.done) {
      _burst.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _burst.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final done = widget.done;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onEdit,
      onSecondaryTapDown: widget.onSecondary,
      child: AnimatedBuilder(
        animation: _burst,
        builder: (context, _) {
          return Stack(
            clipBehavior: Clip.none,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
                decoration: BoxDecoration(
                  color: done
                      ? const Color(0x332A3A18)
                      : AppColors.bg.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: done
                        ? AppColors.accent.withValues(alpha: 0.55)
                        : AppColors.line,
                  ),
                  boxShadow: done
                      ? [
                          BoxShadow(
                            color: AppColors.accent.withValues(
                              alpha: 0.18 * (1 - _pop.value.clamp(0, 1)),
                            ),
                            blurRadius: 16,
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (widget.dragHandle != null) widget.dragHandle!,
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: widget.onToggle,
                        onSecondaryTapDown: widget.onSecondary,
                        child: _CheckMark(done: done, t: done ? 1 : 0),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 240),
                            style: AppText.outfit(
                              fontSize: 15,
                              fontWeight: done
                                  ? FontWeight.w500
                                  : FontWeight.w700,
                              color: done ? AppColors.muted : AppColors.ink,
                              height: 1.25,
                            ),
                            child: Text(
                              widget.task.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                decoration: done
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                                decorationColor: AppColors.accent,
                                decorationThickness: 2,
                              ),
                            ),
                          ),
                          if (widget.task.description.trim().isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              widget.task.description.trim(),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.outfit(
                                fontSize: 12,
                                height: 1.35,
                                color: AppColors.muted,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (_burst.isAnimating || _burst.value > 0)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _BurstPainter(progress: _pop.value),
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

class _CheckMark extends StatelessWidget {
  const _CheckMark({required this.done, required this.t});

  final bool done;
  final double t;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? AppColors.accent : Colors.transparent,
        border: Border.all(
          color: done ? AppColors.accent : AppColors.muted,
          width: 1.6,
        ),
      ),
      child: done
          ? Transform.scale(
              scale: 0.92 + 0.08 * t,
              child: const Icon(
                Icons.check,
                size: 14,
                color: AppColors.accentInk,
              ),
            )
          : null,
    );
  }
}

class _BurstPainter extends CustomPainter {
  _BurstPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(19, size.height / 2);
    final paint = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < 8; i++) {
      final angle = (i / 8) * math.pi * 2 - math.pi / 2;
      final dist = 8 + 22 * progress;
      final opacity = (1 - progress).clamp(0.0, 1.0);
      paint.color = Color.lerp(
        AppColors.accent,
        const Color(0xFFF3EAD8),
        i.isEven ? 0.2 : 0.6,
      )!.withValues(alpha: opacity);
      final pos = center + Offset(math.cos(angle), math.sin(angle)) * dist;
      canvas.drawCircle(pos, 2.4 * (1 - progress * 0.4), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BurstPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
