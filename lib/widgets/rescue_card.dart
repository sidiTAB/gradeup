import 'package:flutter/material.dart';
import 'package:gradeup/theme/app_colors.dart';
import 'package:gradeup/utils/gpa_calculator.dart';

// Rescue-screen-only tier colors (shared with rescue_impossible_section.dart)
const kRescueEasyBg         = Color(0xFFE8F5F0);
const kRescueStretchBg      = Color(0xFFFEF7E6);
const kRescueHardBg         = Color(0xFFFDF0F0);
const kRescueEasyDivider    = Color(0xFFD4E8E0);
const kRescueStretchDivider = Color(0xFFEFE0B8);
const kRescueHardDivider    = Color(0xFFF0D4D4);

class RescueCard extends StatelessWidget {
  final RescueCourseResult result;

  const RescueCard({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final Color bg, gradeColor, dividerColor;

    switch (result.tier) {
      case RescueTier.easy:
        bg           = kRescueEasyBg;
        gradeColor   = AppColors.primary;
        dividerColor = kRescueEasyDivider;
      case RescueTier.stretch:
        bg           = kRescueStretchBg;
        gradeColor   = AppColors.warningAmber;
        dividerColor = kRescueStretchDivider;
      case RescueTier.hard:
        bg           = kRescueHardBg;
        gradeColor   = AppColors.dangerRed;
        dividerColor = kRescueHardDivider;
    }

    final credits = result.course.credits;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:        bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      result.course.name,
                      style: const TextStyle(
                        fontSize:   14,
                        fontWeight: FontWeight.w500,
                        color:      AppColors.textPrimary,
                        height:     1.3,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$credits ${credits == 1 ? "credit" : "credits"}',
                      style: const TextStyle(
                        fontSize:   12,
                        fontWeight: FontWeight.w400,
                        color:      AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Text(
                result.requiredGrade,
                style: TextStyle(
                  fontSize:   24,
                  fontWeight: FontWeight.w700,
                  color:      gradeColor,
                  height:     1.0,
                ),
              ),
            ],
          ),
          Container(
            margin: const EdgeInsets.symmetric(vertical: 12),
            height: 1,
            color:  dividerColor,
          ),
          Text(
            result.message,
            style: TextStyle(
              fontSize:   12,
              fontWeight: FontWeight.w400,
              color:      gradeColor,
              height:     1.4,
            ),
          ),
        ],
      ),
    );
  }
}
