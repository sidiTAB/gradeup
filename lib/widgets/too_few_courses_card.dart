import 'package:flutter/material.dart';
import 'package:gradeup/theme/app_colors.dart';

class TooFewCoursesCard extends StatelessWidget {
  final int      courseCount;
  final IconData icon;

  const TooFewCoursesCard({
    super.key,
    required this.courseCount,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color:        AppColors.cardWhite,
        border:       Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Container(
            width:  40,
            height: 40,
            decoration: const BoxDecoration(
              color: AppColors.primaryLight,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          const SizedBox(height: 12),
          const Text(
            'Add at least 5 courses\nfor meaningful results',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize:   14,
              fontWeight: FontWeight.w400,
              color:      AppColors.textSecondary,
              height:     1.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'A typical semester has 6–8. You have $courseCount so far.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize:   12,
              fontWeight: FontWeight.w400,
              color:      AppColors.textTertiary,
              height:     1.5,
            ),
          ),
        ],
      ),
    );
  }
}
