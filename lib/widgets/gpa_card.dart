import 'package:flutter/material.dart';
import 'package:gradeup/theme/app_colors.dart';
import 'package:gradeup/widgets/gpa_ring.dart';
import 'package:gradeup/widgets/status_badge.dart';

class GPACard extends StatelessWidget {
  final double      currentGPA;
  final double      targetGPA;
  final double      targetPercent;
  final StatusLevel status;
  final String      statusNote;
  final String?     gpaDisplayValue;

  const GPACard({
    super.key,
    required this.currentGPA,
    required this.targetGPA,
    required this.targetPercent,
    required this.status,
    required this.statusNote,
    this.gpaDisplayValue,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color:        AppColors.cardWhite,
        border:       Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          GPARing(
            value:         currentGPA,
            max:           4.0,
            size:          88,
            valueFontSize: 19,
            displayValue:  gpaDisplayValue,
          ),

          const SizedBox(width: 20),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize:       MainAxisSize.min,
              children: [
                const Text(
                  'TARGET',
                  style: TextStyle(
                    fontSize:      11,
                    fontWeight:    FontWeight.w400,
                    color:         AppColors.textTertiary,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  targetGPA.toStringAsFixed(2),
                  style: const TextStyle(
                    fontSize:   16,
                    fontWeight: FontWeight.w600,
                    color:      AppColors.primary,
                  ),
                ),
                const SizedBox(height: 8),
                _TargetBar(progress: targetPercent),
                const SizedBox(height: 8),
                StatusBadge(level: status),
                const SizedBox(height: 4),
                Text(
                  statusNote,
                  style: const TextStyle(
                    fontSize:   11,
                    fontWeight: FontWeight.w400,
                    color:      AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TargetBar extends StatelessWidget {
  final double progress;

  const _TargetBar({required this.progress});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween:    Tween<double>(begin: 0.0, end: progress),
      duration: const Duration(milliseconds: 1200),
      curve:    Curves.easeOutExpo,
      builder: (context, value, _) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(100),
          child: SizedBox(
            height: 4,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Track
                Container(color: AppColors.border),
                // Fill — white, grows left-to-right
                Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: value,
                    child: Container(color: AppColors.primary),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
