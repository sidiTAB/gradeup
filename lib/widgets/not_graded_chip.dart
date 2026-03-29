import 'package:flutter/material.dart';
import 'package:gradeup/theme/app_colors.dart';

class NotGradedChip extends StatelessWidget {
  final bool         isSelected;
  final VoidCallback onTap;

  const NotGradedChip({
    super.key,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        height: 40,
        child: Stack(
          children: [
            Positioned.fill(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primaryLight : Colors.transparent,
                  border: isSelected
                      ? Border.all(color: AppColors.primary)
                      : null,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            if (!isSelected)
              Positioned.fill(
                child: CustomPaint(
                  painter: _DashedRectPainter(color: const Color(0xFFD4D4D0)),
                ),
              ),
            Center(
              child: Text(
                'Not graded yet',
                style: TextStyle(
                  fontSize:   14,
                  fontWeight: FontWeight.w500,
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedRectPainter extends CustomPainter {
  final Color color;
  static const double _radius  = 10.0;
  static const double _dashLen = 4.0;
  static const double _gapLen  = 4.0;

  const _DashedRectPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color       = color
      ..style       = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final rect   = Rect.fromLTWH(0.5, 0.5, size.width - 1.0, size.height - 1.0);
    final rrect  = RRect.fromRectAndRadius(rect, const Radius.circular(_radius));
    final source = Path()..addRRect(rrect);

    final dashed = Path();
    for (final metric in source.computeMetrics()) {
      double dist = 0;
      bool   draw = true;
      while (dist < metric.length) {
        final segLen = draw ? _dashLen : _gapLen;
        if (draw) {
          dashed.addPath(
            metric.extractPath(dist, dist + segLen),
            Offset.zero,
          );
        }
        dist += segLen;
        draw  = !draw;
      }
    }
    canvas.drawPath(dashed, paint);
  }

  @override
  bool shouldRepaint(_DashedRectPainter old) => old.color != color;
}
