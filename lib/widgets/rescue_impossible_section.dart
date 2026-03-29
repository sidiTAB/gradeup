import 'package:flutter/material.dart';
import 'package:gradeup/theme/app_colors.dart';
import 'package:gradeup/widgets/rescue_card.dart'; // kRescueEasyBg

class RescueImpossibleSection extends StatelessWidget {
  final double       maxAchievable;
  final double       suggested;
  final VoidCallback onAdjust;

  const RescueImpossibleSection({
    super.key,
    required this.maxAchievable,
    required this.suggested,
    required this.onAdjust,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color:        AppColors.cardWhite,
              border:       Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                Container(
                  width:  48,
                  height: 48,
                  decoration: const BoxDecoration(
                    color: AppColors.dangerLight,
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Text(
                      '×',
                      style: TextStyle(
                        fontSize:   28,
                        fontWeight: FontWeight.w400,
                        color:      AppColors.dangerRed,
                        height:     1.0,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  "This target isn't reachable",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize:   18,
                    fontWeight: FontWeight.w600,
                    color:      AppColors.textPrimary,
                    height:     1.25,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "With straight A's in every remaining course,"
                  " the highest GPA you can reach is",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize:   14,
                    fontWeight: FontWeight.w400,
                    color:      AppColors.textSecondary,
                    height:     1.55,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  maxAchievable.toStringAsFixed(2),
                  style: const TextStyle(
                    fontSize:   32,
                    fontWeight: FontWeight.w700,
                    color:      AppColors.textPrimary,
                    height:     1.0,
                  ),
                ),
                const SizedBox(height: 20),
                const Divider(color: AppColors.border, height: 1),
                const SizedBox(height: 16),
                RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: const TextStyle(
                      fontSize:   14,
                      fontWeight: FontWeight.w400,
                      color:      AppColors.textSecondary,
                      height:     1.5,
                    ),
                    children: [
                      const TextSpan(text: 'Try setting your target to '),
                      TextSpan(
                        text: suggested.toStringAsFixed(2),
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color:      AppColors.textPrimary,
                        ),
                      ),
                      const TextSpan(text: ' or lower'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: onAdjust,
                  child: Container(
                    height: 44,
                    width:  double.infinity,
                    decoration: BoxDecoration(
                      border:       Border.all(color: AppColors.primary),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: Text(
                        'Adjust my target',
                        style: TextStyle(
                          fontSize:   14,
                          fontWeight: FontWeight.w500,
                          color:      AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color:        kRescueEasyBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              'A ${maxAchievable.toStringAsFixed(2)} is still achievable.'
              ' Lower your target and work the plan.',
              style: const TextStyle(
                fontSize:   13,
                fontWeight: FontWeight.w400,
                color:      AppColors.primary,
                height:     1.55,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
