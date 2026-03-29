import 'package:flutter/material.dart';
import 'package:gradeup/utils/gpa_calculator.dart';
import 'package:gradeup/theme/app_colors.dart';

// Impact rank card. Rank-1 gets a teal left accent strip.
class ImpactCard extends StatelessWidget {
  final ImpactResult result;
  final bool         barMounted;

  const ImpactCard({
    super.key,
    required this.result,
    required this.barMounted,
  });

  @override
  Widget build(BuildContext context) {
    final isTop    = result.isTop;
    final barColor = isTop ? AppColors.primary : const Color(0xFFB8DDD0);
    final weight   = result.weightPercent.round();

    // The top card has a 3-px teal strip on its left edge,
    // achieved by ClipRRect + Positioned overlay.
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Stack(
        children: [
          // Card background (full border for non-top, no border for top)
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.cardWhite,
                border: isTop ? null : Border.all(color: AppColors.border),
              ),
            ),
          ),
          // Left accent strip (top card only)
          if (isTop)
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: Container(width: 3, color: AppColors.primary),
            ),
          // Content
          Padding(
            padding: EdgeInsets.fromLTRB(isTop ? 19.0 : 16.0, 16, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Rank row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '#${result.rank}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: isTop ? AppColors.primary : AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Course name + credits
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Expanded(
                      child: Text(
                        result.course.name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${result.course.credits} '
                      '${result.course.credits == 1 ? 'credit' : 'credits'}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Weight bar with staggered mount animation
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: Container(
                    height: 6,
                    color: AppColors.border,
                    alignment: Alignment.centerLeft,
                    child: AnimatedFractionallySizedBox(
                      alignment:   Alignment.centerLeft,
                      duration:    Duration(milliseconds: 600 + result.rank * 120),
                      curve:       Curves.easeOutBack,
                      widthFactor: barMounted
                          ? (weight / 100.0).clamp(0.0, 1.0)
                          : 0.0,
                      child: Container(color: barColor),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                // Stats row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '$weight% weight',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      result.gpaDelta > 0.001
                          ? '+${result.gpaDelta.toStringAsFixed(2)} per grade'
                          : '—',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                // "Not graded" tag (ungraded courses only)
                if (!result.course.isGraded) ...[
                  const SizedBox(height: 10),
                  const Text(
                    'Not graded',
                    style: TextStyle(
                      fontSize: 12,
                      color:    AppColors.textTertiary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
