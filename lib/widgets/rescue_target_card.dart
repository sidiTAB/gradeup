import 'package:flutter/material.dart';
import 'package:gradeup/theme/app_colors.dart';

class RescueTargetCard extends StatelessWidget {
  final double target;
  final double currentGPA;
  final double maxAchievable;
  final bool   isImpossible;
  final bool   showMaxIndicator;
  final void Function(double) onChanged;
  final void Function(double) onChangeEnd;

  const RescueTargetCard({
    super.key,
    required this.target,
    required this.currentGPA,
    required this.maxAchievable,
    required this.isImpossible,
    required this.showMaxIndicator,
    required this.onChanged,
    required this.onChangeEnd,
  });

  @override
  Widget build(BuildContext context) {
    final accentColor = isImpossible ? AppColors.dangerRed : AppColors.primary;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color:        AppColors.cardWhite,
        border:       Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Target GPA',
                style: TextStyle(
                  fontSize:   13,
                  fontWeight: FontWeight.w400,
                  color:      AppColors.textSecondary,
                ),
              ),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 250),
                style: TextStyle(
                  fontSize:   24,
                  fontWeight: FontWeight.w700,
                  color:      accentColor,
                  height:     1.0,
                ),
                child: Text(target.toStringAsFixed(2)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _SliderSection(
            value:            target,
            maxAchievable:    maxAchievable,
            isImpossible:     isImpossible,
            showMaxIndicator: showMaxIndicator,
            accentColor:      accentColor,
            onChanged:        onChanged,
            onChangeEnd:      onChangeEnd,
          ),
          const SizedBox(height: 6),
          Center(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(
                  fontSize:   13,
                  fontWeight: FontWeight.w400,
                  color:      AppColors.textSecondary,
                ),
                children: [
                  const TextSpan(text: 'Your current GPA is '),
                  TextSpan(
                    text: currentGPA > 0
                        ? currentGPA.toStringAsFixed(2)
                        : '—',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color:      AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SliderSection extends StatelessWidget {
  final double value;
  final double maxAchievable;
  final bool   isImpossible;
  final bool   showMaxIndicator;
  final Color  accentColor;
  final void Function(double) onChanged;
  final void Function(double) onChangeEnd;

  static const double _min = 1.0;
  static const double _max = 4.0;

  const _SliderSection({
    required this.value,
    required this.maxAchievable,
    required this.isImpossible,
    required this.showMaxIndicator,
    required this.accentColor,
    required this.onChanged,
    required this.onChangeEnd,
  });

  @override
  Widget build(BuildContext context) {
    final tickFraction = showMaxIndicator
        ? ((maxAchievable - _min) / (_max - _min)).clamp(0.0, 1.0)
        : 0.0;
    final tickColor =
        isImpossible ? AppColors.dangerRed : const Color(0xFFB8DDD0);

    // LayoutBuilder lets us calculate pixel positions for the tick label.
    return LayoutBuilder(builder: (context, constraints) {
      const thumbRadius = 11.0;
      final w      = constraints.maxWidth;
      final usable = w - 2 * thumbRadius;
      final tickX  = thumbRadius + tickFraction * usable;

      return Column(
        children: [
          Stack(
            children: [
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight:        4,
                  activeTrackColor:   accentColor,
                  inactiveTrackColor: AppColors.border,
                  overlayShape:       SliderComponentShape.noOverlay,
                  thumbShape:         _CircleThumbShape(borderColor: accentColor),
                ),
                child: Slider(
                  min:         _min,
                  max:         _max,
                  divisions:   30,
                  value:       value,
                  onChanged:   onChanged,
                  onChangeEnd: onChangeEnd,
                ),
              ),
              if (showMaxIndicator)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _TickPainter(
                          fraction: tickFraction, color: tickColor),
                    ),
                  ),
                ),
            ],
          ),
          // Labels: "1.0" on left, "4.0" on right, "max X.XX" at tick.
          // End label hidden when max label overlaps it (within 15%).
          SizedBox(
            height: 16,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                if (!showMaxIndicator || tickFraction >= 0.15)
                  const Positioned(
                    left: 0, top: 0,
                    child: Text('1.0',
                        style: TextStyle(
                            fontSize: 11, color: AppColors.textTertiary)),
                  ),
                if (showMaxIndicator)
                  Positioned(
                    left: (tickX - 22).clamp(0.0, w - 58.0),
                    top: 0,
                    child: Text(
                      'max ${maxAchievable.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 11,
                        color: isImpossible
                            ? AppColors.dangerRed
                            : AppColors.textTertiary,
                      ),
                    ),
                  ),
                if (!showMaxIndicator || tickFraction <= 0.85)
                  const Positioned(
                    right: 0, top: 0,
                    child: Text('4.0',
                        style: TextStyle(
                            fontSize: 11, color: AppColors.textTertiary)),
                  ),
              ],
            ),
          ),
        ],
      );
    });
  }
}

class _CircleThumbShape extends SliderComponentShape {
  final Color borderColor;

  const _CircleThumbShape({required this.borderColor});

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) =>
      const Size(22, 22);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final canvas = context.canvas;
    canvas.drawCircle(center, 11, Paint()..color = Colors.white);
    canvas.drawCircle(
      center, 10,
      Paint()
        ..color       = borderColor
        ..style       = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }
}

class _TickPainter extends CustomPainter {
  final double fraction;
  final Color  color;

  const _TickPainter({required this.fraction, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    const thumbRadius = 11.0;
    final x  = thumbRadius + fraction * (size.width - 2 * thumbRadius);
    final cy = size.height / 2;
    canvas.drawLine(
      Offset(x, cy - 8),
      Offset(x, cy + 8),
      Paint()
        ..color       = color
        ..strokeWidth = 2
        ..strokeCap   = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_TickPainter old) =>
      old.fraction != fraction || old.color != color;
}
