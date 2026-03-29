import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:gradeup/theme/app_colors.dart';

// Animated circular GPA ring. Tweens to [value] on update.
class GPARing extends StatefulWidget {
  final double  value; // current GPA (drives animation)
  final double  max;   // max GPA (4.0)
  final double  size;
  final double  valueFontSize;
  /// If set, overrides the numeric GPA text in the center (e.g. '—' for no data).
  final String? displayValue;

  const GPARing({
    super.key,
    required this.value,
    required this.max,
    this.size = 120,
    this.valueFontSize = 20,
    this.displayValue,
  });

  @override
  State<GPARing> createState() => _GPARingState();
}

class _GPARingState extends State<GPARing> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _progressAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _progressAnim = Tween<double>(begin: 0.0, end: _clamp(widget.value / widget.max))
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutExpo));

    // Brief delay so the animation is visible on first render.
    Future.delayed(const Duration(milliseconds: 120), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void didUpdateWidget(GPARing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value || oldWidget.max != widget.max) {
      _progressAnim = Tween<double>(
        begin: _progressAnim.value,
        end: _clamp(widget.value / widget.max),
      ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutExpo));
      _controller
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _clamp(double v) => v.clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _progressAnim,
      builder: (context, _) {
        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: CustomPaint(
            painter: _RingPainter(progress: _progressAnim.value),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.displayValue ?? widget.value.toStringAsFixed(2),
                    style: TextStyle(
                      fontSize: widget.valueFontSize,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                      height: 1.0,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress; // 0.0 → 1.0

  const _RingPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center      = Offset(size.width / 2, size.height / 2);
    const strokeWidth = 6.0;
    final radius      = (size.shortestSide - strokeWidth) / 2;
    final rect        = Rect.fromCircle(center: center, radius: radius);

    // Track (background circle)
    final trackPaint = Paint()
      ..color      = AppColors.border
      ..style      = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, trackPaint);

    // Progress arc — starts at the top (−π/2)
    if (progress > 0) {
      final arcPaint = Paint()
        ..color      = AppColors.primary
        ..style      = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap  = StrokeCap.round;
      canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * progress, false, arcPaint);
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress;
}
